<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UserController extends Controller
{
    private const ROLE_LABELS = [
        'super_admin' => 'Super Admin',
        'owner' => 'Owner / Director',
        'admin_gudang' => 'Admin Gudang',
        'purchasing' => 'Purchasing',
        'sales' => 'Sales',
        'finance' => 'Finance',
    ];
    public function index(): JsonResponse
    {
        $users = User::query()
            ->orderBy('id')
            ->get([
                'id',
                'name',
                'email',
                'role',
                'role_label',
                'department',
                'is_active',
                'failed_login_attempts',
                'locked_until',
                'last_login_at',
            ]);

        return response()->json(['users' => $users]);
    }

    public function toggleActive(Request $request, User $user): JsonResponse
    {
        if ((int) $user->id === (int) $request->user()->id) {
            return response()->json([
                'message' => 'Super Admin tidak dapat menonaktifkan akunnya sendiri.',
            ], 422);
        }

        $user->update(['is_active' => !$user->is_active]);

        AuditLogger::record(
            $user->is_active ? 'user.activated' : 'user.deactivated',
            'users',
            $request->user(),
            'User',
            $user->id,
            ['target_email' => $user->email, 'is_active' => $user->is_active],
            $request
        );

        return response()->json($user->only([
            'id', 'name', 'email', 'role', 'role_label', 'department',
            'is_active', 'failed_login_attempts', 'locked_until', 'last_login_at',
        ]));
    }

    public function unlock(Request $request, User $user): JsonResponse
    {
        $user->update([
            'failed_login_attempts' => 0,
            'locked_until' => null,
        ]);

        AuditLogger::record(
            'user.unlocked',
            'users',
            $request->user(),
            'User',
            $user->id,
            ['target_email' => $user->email],
            $request
        );

        return response()->json($user->only([
            'id', 'name', 'email', 'role', 'role_label', 'department',
            'is_active', 'failed_login_attempts', 'locked_until', 'last_login_at',
        ]));
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:120'],
            'email' => ['required', 'email', 'max:160', 'unique:users,email'],
            'role' => ['required', 'in:super_admin,owner,admin_gudang,purchasing,sales,finance'],
            'department' => ['required', 'string', 'max:100'],
            'password' => ['required', 'string', 'min:8', 'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/'],
        ], [
            'password.regex' => 'Kata sandi wajib minimal 8 karakter dengan huruf besar, huruf kecil, dan angka.',
        ]);

        $parts = preg_split('/\s+/', trim($validated['name'])) ?: [];
        $initials = strtoupper(
            substr($parts[0] ?? 'U', 0, 1) . substr($parts[1] ?? ($parts[0] ?? 'S'), 0, 1)
        );

        $user = User::create([
            'name' => $validated['name'],
            'email' => strtolower(trim($validated['email'])),
            'password' => Hash::make($validated['password']),
            'role' => $validated['role'],
            'role_label' => self::ROLE_LABELS[$validated['role']] ?? $validated['role'],
            'department' => $validated['department'],
            'initials' => $initials,
            'is_active' => true,
        ]);

        AuditLogger::record(
            'user.created',
            'users',
            $request->user(),
            'User',
            $user->id,
            ['target_email' => $user->email, 'role' => $user->role],
            $request
        );

        return response()->json($user->only([
            'id', 'name', 'email', 'role', 'role_label', 'department',
            'is_active', 'failed_login_attempts', 'locked_until', 'last_login_at',
        ]), 201);
    }

    public function resetPassword(Request $request, User $user): JsonResponse
    {
        $validated = $request->validate([
            'password' => ['required', 'string', 'min:8', 'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$/'],
        ], [
            'password.regex' => 'Kata sandi wajib minimal 8 karakter dengan huruf besar, huruf kecil, dan angka.',
        ]);

        $user->update([
            'password' => Hash::make($validated['password']),
            'failed_login_attempts' => 0,
            'locked_until' => null,
        ]);

        // Revoke active tokens so old sessions cannot remain logged in
        $user->tokens()->delete();

        AuditLogger::record(
            'user.password_reset',
            'users',
            $request->user(),
            'User',
            $user->id,
            ['target_email' => $user->email],
            $request
        );

        return response()->json(['message' => "Kata sandi {$user->email} berhasil direset."]);
    }
}
