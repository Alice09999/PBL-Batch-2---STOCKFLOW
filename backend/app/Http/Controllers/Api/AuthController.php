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
use Illuminate\Support\Facades\Crypt;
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

    public function myDataExport(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $loginLogs = AuditLog::query()
            ->where('actor_id', $user->id)
            ->orderByDesc('sequence_no')
            ->limit(50)
            ->get(['sequence_no', 'event_type', 'module', 'ip_address', 'created_at']);

        $comments = DB::table('approval_comments')
            ->where('user_id', $user->id)
            ->orderByDesc('id')
            ->limit(50)
            ->get(['id', 'approval_request_id', 'comment', 'created_at']);

        $tokens = $user->tokens()
            ->get(['id', 'name', 'last_used_at', 'expires_at', 'created_at']);

        AuditLogger::record('auth.my_data_exported', 'keamanan', $user, 'User', $user->id, [], $request);

        return response()->json([
            'exported_at_utc' => now('UTC')->toIso8601String(),
            'profile' => $this->serializeUser($user),
            'api_tokens' => $tokens,
            'recent_activity_logs' => $loginLogs,
            'approval_comments' => $comments,
        ]);
    }

    public function sendMagicLink(Request $request): JsonResponse
    {
        $validated = $request->validate(['email' => ['required', 'email']]);
        $email = strtolower(trim($validated['email']));
        $user = User::whereRaw('LOWER(email) = ?', [$email])->where('is_active', true)->first();

        $rawToken = Str::random(40);
        if ($user) {
            DB::table('magic_link_tokens')->insert([
                'email' => $user->email,
                'token_hash' => hash('sha256', $rawToken),
                'expires_at' => now()->addMinutes(15),
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            AuditLogger::record('auth.magic_link_sent', 'auth', $user, 'User', $user->id, [], $request);
        }

        return response()->json([
            'message' => 'Jika email terdaftar, tautan masuk sekali pakai telah dibuat.',
            'dev_magic_token' => ($user && app()->environment('local', 'testing')) ? $rawToken : null,
        ]);
    }

    public function loginWithMagicLink(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'token' => ['required', 'string'],
        ]);

        $email = strtolower(trim($validated['email']));
        $record = DB::table('magic_link_tokens')
            ->where('email', $email)
            ->where('token_hash', hash('sha256', $validated['token']))
            ->whereNull('used_at')
            ->where('expires_at', '>', now())
            ->first();

        $user = $record ? User::whereRaw('LOWER(email) = ?', [$email])->where('is_active', true)->first() : null;
        if (!$user || !$record) {
            return response()->json(['message' => 'Tautan masuk tidak valid atau kedaluwarsa.'], 422);
        }

        DB::table('magic_link_tokens')->where('id', $record->id)->update(['used_at' => now(), 'updated_at' => now()]);
        $user->forceFill(['last_login_at' => now(), 'email_verified_at' => $user->email_verified_at ?? now()])->save();

        DB::table('trusted_devices')->insert([
            'user_id' => $user->id,
            'device_name' => Str::limit((string) ($request->userAgent() ?: 'Web Browser'), 110, ''),
            'ip_address' => $request->ip(),
            'last_seen_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $token = $user->createToken('stockflow-magic', ['role:' . $user->role], now()->addHours(12))->plainTextToken;
        AuditLogger::record('auth.magic_login.success', 'auth', $user, 'User', $user->id, [], $request);

        return response()->json(['token' => $token, 'user' => $this->serializeUser($user)]);
    }

    public function verifyEmail(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $user->forceFill(['email_verified_at' => now()])->save();
        AuditLogger::record('auth.email_verified', 'auth', $user, 'User', $user->id, [], $request);

        return response()->json(['email_verified_at' => $user->email_verified_at?->toIso8601String()]);
    }

    public function trustedDevices(Request $request): JsonResponse
    {
        $devices = DB::table('trusted_devices')
            ->where('user_id', $request->user()->id)
            ->whereNull('revoked_at')
            ->orderByDesc('id')
            ->get();

        return response()->json(['devices' => $devices]);
    }

    public function registerTrustedDevice(Request $request): JsonResponse
    {
        $validated = $request->validate(['device_name' => ['required', 'string', 'max:120']]);
        $id = DB::table('trusted_devices')->insertGetId([
            'user_id' => $request->user()->id,
            'device_name' => $validated['device_name'],
            'ip_address' => $request->ip(),
            'last_seen_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return response()->json(['id' => $id, 'device_name' => $validated['device_name']], 201);
    }

    public function revokeTrustedDevice(Request $request, int $id): JsonResponse
    {
        DB::table('trusted_devices')
            ->where('id', $id)
            ->where('user_id', $request->user()->id)
            ->update(['revoked_at' => now(), 'updated_at' => now()]);

        return response()->json(['message' => 'Perangkat tepercaya dicabut.']);
    }

    public function externalIdentities(Request $request): JsonResponse
    {
        $items = DB::table('external_identities')
            ->where('user_id', $request->user()->id)
            ->get(['id', 'provider', 'provider_user_id', 'provider_email', 'created_at']);

        return response()->json(['identities' => $items]);
    }

    public function linkExternalIdentity(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'provider' => ['required', 'in:sso_local,google_sim,github_sim'],
            'provider_user_id' => ['required', 'string', 'max:120'],
            'provider_email' => ['required', 'email'],
        ]);

        $id = DB::table('external_identities')->insertGetId([
            'user_id' => $request->user()->id,
            'provider' => $validated['provider'],
            'provider_user_id' => $validated['provider_user_id'],
            'provider_email' => strtolower($validated['provider_email']),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        AuditLogger::record('auth.external_linked', 'auth', $request->user(), 'ExternalIdentity', $id, $validated, $request);

        return response()->json(['id' => $id, 'provider' => $validated['provider']], 201);
    }

    public function unlinkExternalIdentity(Request $request, int $id): JsonResponse
    {
        DB::table('external_identities')->where('id', $id)->where('user_id', $request->user()->id)->delete();

        return response()->json(['message' => 'Tautan identitas eksternal dilepas.']);
    }

    public function updateEncryptedNote(Request $request): JsonResponse
    {
        $validated = $request->validate(['note' => ['required', 'string', 'max:500']]);
        /** @var User $user */
        $user = $request->user();
        $user->forceFill(['encrypted_identity_note' => Crypt::encryptString($validated['note'])])->save();

        return response()->json([
            'stored_encrypted' => true,
            'decrypted_preview' => Crypt::decryptString((string) $user->encrypted_identity_note),
        ]);
    }

    public function deleteMyAccount(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $anonEmail = 'deleted_' . $user->id . '_' . time() . '@anonymized.local';
        $user->tokens()->delete();
        $user->forceFill([
            'name' => 'Pengguna Terhapus #' . $user->id,
            'email' => $anonEmail,
            'is_active' => false,
            'encrypted_identity_note' => null,
        ])->save();

        AuditLogger::record('auth.account_anonymized', 'keamanan', $user, 'User', $user->id, [], $request);

        return response()->json(['message' => 'Akun dinonaktifkan dan data pribadi dianonimkan.']);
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
