<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\RbacMatrix;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    private const MAX_FAILED_ATTEMPTS = 5;
    private const LOCKOUT_MINUTES = 15;

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
            'otp_code' => ['nullable', 'string'],
        ]);

        $email = strtolower(trim($validated['email']));
        $user = User::whereRaw('LOWER(email) = ?', [$email])->first();

        if (!$user || !$user->is_active) {
            AuditLogger::record(
                'auth.login.failed',
                'auth',
                null,
                'User',
                null,
                ['reason' => 'unknown_or_inactive_account', 'email' => $email],
                $request,
                $email,
                'anonymous'
            );

            return response()->json(['message' => 'Email atau kata sandi tidak valid.'], 401);
        }

        if ($user->locked_until && $user->locked_until->isFuture()) {
            AuditLogger::record(
                'auth.login.blocked',
                'auth',
                $user,
                'User',
                $user->id,
                ['locked_until' => $user->locked_until->toIso8601String()],
                $request
            );

            return response()->json([
                'message' => 'Akun terkunci sementara karena terlalu banyak percobaan gagal. Coba lagi nanti.',
                'locked_until' => $user->locked_until->toIso8601String(),
            ], 423);
        }

        if (!Hash::check($validated['password'], $user->password)) {
            $attempts = $user->failed_login_attempts + 1;
            $updates = ['failed_login_attempts' => $attempts];
            if ($attempts >= self::MAX_FAILED_ATTEMPTS) {
                $updates['locked_until'] = now()->addMinutes(self::LOCKOUT_MINUTES);
            }
            $user->forceFill($updates)->save();

            AuditLogger::record(
                $attempts >= self::MAX_FAILED_ATTEMPTS ? 'auth.account.locked' : 'auth.login.failed',
                'auth',
                $user,
                'User',
                $user->id,
                ['failed_attempts' => $attempts],
                $request
            );

            return response()->json(['message' => 'Email atau kata sandi tidak valid.'], 401);
        }

        if ($user->two_factor_enabled) {
            $cacheKey = '2fa_otp:' . $user->id;
            $providedOtp = trim((string) ($validated['otp_code'] ?? ''));

            if ($providedOtp === '') {
                $otp = (string) random_int(100000, 999999);
                Cache::put($cacheKey, $otp, now()->addMinutes(5));

                AuditLogger::record(
                    'auth.2fa_challenged',
                    'auth',
                    $user,
                    'User',
                    $user->id,
                    ['email' => $user->email],
                    $request
                );

                return response()->json([
                    'requires_2fa' => true,
                    'message' => 'Verifikasi 2 langkah aktif. Masukkan kode OTP 6 digit untuk melanjutkan.',
                    'dev_otp_code' => app()->environment('local', 'testing') ? $otp : null,
                ]);
            }

            $expectedOtp = Cache::get($cacheKey);
            if (!$expectedOtp || !hash_equals((string) $expectedOtp, $providedOtp)) {
                AuditLogger::record(
                    'auth.2fa_failed',
                    'auth',
                    $user,
                    'User',
                    $user->id,
                    ['email' => $user->email],
                    $request
                );

                return response()->json(['message' => 'Kode OTP 2FA tidak valid atau sudah kedaluwarsa.'], 422);
            }

            Cache::forget($cacheKey);
        }

        $user->forceFill([
            'failed_login_attempts' => 0,
            'locked_until' => null,
            'last_login_at' => now(),
        ])->save();

        $token = $user->createToken('stockflow-web', ['role:' . $user->role], now()->addHours(12))->plainTextToken;

        AuditLogger::record(
            'auth.login.success',
            'auth',
            $user,
            'User',
            $user->id,
            ['role' => $user->role],
            $request
        );

        return response()->json([
            'token' => $token,
            'user' => $this->serializeUser($user),
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        return response()->json([
            'user' => $this->serializeUser($user),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        AuditLogger::record('auth.logout', 'auth', $user, 'User', $user->id, [], $request);

        $user->currentAccessToken()?->delete();

        return response()->json(['message' => 'Berhasil keluar.']);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
        ]);

        $email = strtolower(trim($validated['email']));
        $user = User::whereRaw('LOWER(email) = ?', [$email])->first();

        if (!$user || !$user->is_active) {
            return response()->json([
                'message' => 'Jika email terdaftar dan aktif, token reset kata sandi telah dibuat.',
            ]);
        }

        $plainToken = Str::random(32);
        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $user->email],
            [
                'token' => hash('sha256', $plainToken),
                'created_at' => now('UTC'),
            ]
        );

        AuditLogger::record(
            'auth.password_reset.requested',
            'auth',
            $user,
            'User',
            $user->id,
            ['email' => $user->email],
            $request
        );

        return response()->json([
            'message' => 'Token reset kata sandi sekali pakai telah dibuat (berlaku 15 menit).',
            // Exposed in non-production for local demo without SMTP server
            'dev_reset_token' => app()->environment('production') ? null : $plainToken,
        ]);
    }

    public function resetPasswordWithToken(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'token' => ['required', 'string'],
            'password' => [
                'required',
                'string',
                'min:8',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/',
            ],
        ], [
            'password.regex' => 'Kata sandi wajib minimal 8 karakter dan mengandung huruf besar, huruf kecil, serta angka.',
        ]);

        $email = strtolower(trim($validated['email']));
        $record = DB::table('password_reset_tokens')->whereRaw('LOWER(email) = ?', [$email])->first();

        if (!$record || !hash_equals((string) $record->token, hash('sha256', $validated['token']))) {
            return response()->json(['message' => 'Token reset tidak valid atau sudah digunakan.'], 422);
        }

        if (\Carbon\Carbon::parse($record->created_at, 'UTC')->addMinutes(15)->isPast()) {
            DB::table('password_reset_tokens')->where('email', $record->email)->delete();

            return response()->json(['message' => 'Token reset sudah kedaluwarsa (lebih dari 15 menit).'], 422);
        }

        $user = User::whereRaw('LOWER(email) = ?', [$email])->firstOrFail();
        $user->update([
            'password' => Hash::make($validated['password']),
            'failed_login_attempts' => 0,
            'locked_until' => null,
        ]);
        $user->tokens()->delete();
        DB::table('password_reset_tokens')->where('email', $record->email)->delete();

        AuditLogger::record(
            'auth.password_reset.completed',
            'auth',
            $user,
            'User',
            $user->id,
            ['email' => $user->email],
            $request
        );

        return response()->json(['message' => 'Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru.']);
    }

    public function loginHistory(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $history = AuditLog::query()
            ->where('actor_id', $user->id)
            ->where('module', 'auth')
            ->orderByDesc('sequence_no')
            ->limit(20)
            ->get(['sequence_no', 'event_type', 'ip_address', 'user_agent', 'created_at']);

        return response()->json(['history' => $history]);
    }

    public function changePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'new_password' => [
                'required',
                'string',
                'min:8',
                'different:current_password',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/',
            ],
        ], [
            'new_password.regex' => 'Kata sandi baru wajib minimal 8 karakter dengan huruf besar, huruf kecil, dan angka.',
            'new_password.different' => 'Kata sandi baru harus berbeda dari kata sandi lama.',
        ]);

        /** @var User $user */
        $user = $request->user();
        if (!Hash::check($validated['current_password'], $user->password)) {
            return response()->json(['message' => 'Kata sandi lama tidak sesuai.'], 422);
        }

        $user->update(['password' => Hash::make($validated['new_password'])]);

        AuditLogger::record(
            'auth.password_changed',
            'auth',
            $user,
            'User',
            $user->id,
            ['email' => $user->email],
            $request
        );

        return response()->json(['message' => 'Kata sandi Anda berhasil diperbarui.']);
    }

    public function listTokens(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $tokens = $user->tokens()
            ->orderByDesc('id')
            ->get(['id', 'name', 'last_used_at', 'expires_at', 'created_at']);

        return response()->json(['tokens' => $tokens]);
    }

    public function createApiToken(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:60'],
        ]);

        /** @var User $user */
        $user = $request->user();
        $plainText = $user->createToken($validated['name'], ['role:' . $user->role], now()->addDays(30))->plainTextToken;

        AuditLogger::record(
            'auth.api_token.created',
            'api',
            $user,
            'PersonalAccessToken',
            null,
            ['token_name' => $validated['name']],
            $request
        );

        return response()->json([
            'name' => $validated['name'],
            'plain_text_token' => $plainText,
        ], 201);
    }

    public function revokeToken(Request $request, int $id): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $deleted = $user->tokens()->where('id', $id)->delete();

        if ($deleted === 0) {
            return response()->json(['message' => 'Token tidak ditemukan.'], 404);
        }

        AuditLogger::record(
            'auth.api_token.revoked',
            'api',
            $user,
            'PersonalAccessToken',
            $id,
            [],
            $request
        );

        return response()->json(['message' => 'API key berhasil dicabut.']);
    }

    public function logoutAll(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $revokedCount = $user->tokens()->delete();

        AuditLogger::record(
            'auth.logout_all',
            'auth',
            $user,
            'User',
            $user->id,
            ['revoked_tokens' => $revokedCount],
            $request
        );

        return response()->json([
            'message' => 'Berhasil keluar dari seluruh perangkat aktif.',
            'revoked_tokens' => $revokedCount,
        ]);
    }

    public function toggleTwoFactor(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'enabled' => ['required', 'boolean'],
        ]);

        /** @var User $user */
        $user = $request->user();
        $user->forceFill(['two_factor_enabled' => $validated['enabled']])->save();

        AuditLogger::record(
            'auth.2fa_toggled',
            'auth',
            $user,
            'User',
            $user->id,
            ['two_factor_enabled' => $validated['enabled']],
            $request
        );

        return response()->json([
            'two_factor_enabled' => (bool) $user->two_factor_enabled,
            'message' => $validated['enabled']
                ? 'Verifikasi 2 Langkah (2FA OTP) diaktifkan untuk akun Anda.'
                : 'Verifikasi 2 Langkah (2FA OTP) dinonaktifkan.',
        ]);
    }

    /**
     * @return array<string, mixed>
     */
    private function serializeUser(User $user): array
    {
        $permissions = [];
        foreach (array_keys(RbacMatrix::MATRIX) as $module) {
            $permissions[$module] = RbacMatrix::accessLevel($user->role, $module);
        }

        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'role_label' => $user->role_label,
            'department' => $user->department,
            'initials' => $user->initials,
            'last_login_at' => $user->last_login_at?->toIso8601String(),
            'two_factor_enabled' => (bool) $user->two_factor_enabled,
            'permissions' => $permissions,
        ];
    }
}
