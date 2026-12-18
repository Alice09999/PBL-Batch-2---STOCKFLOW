<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Jobs\ProcessEmailOutboxJob;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\RbacMatrix;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

class GovernanceController extends Controller
{
    public function roleHierarchy(): JsonResponse
    {
        return response()->json([
            'hierarchy' => [
                'super_admin' => ['level' => 100, 'inherits' => ['owner', 'admin_gudang', 'purchasing', 'sales', 'finance']],
                'owner' => ['level' => 80, 'inherits' => ['finance']],
                'admin_gudang' => ['level' => 50, 'inherits' => []],
                'purchasing' => ['level' => 50, 'inherits' => []],
                'sales' => ['level' => 50, 'inherits' => []],
                'finance' => ['level' => 60, 'inherits' => []],
            ],
            'matrix' => RbacMatrix::MATRIX,
        ]);
    }

    public function grantTemporaryPermission(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'module' => ['required', 'string', 'max:40'],
            'access_level' => ['required', 'in:view,full'],
            'hours' => ['required', 'integer', 'min:1', 'max:720'],
        ]);

        $id = DB::table('temporary_permissions')->insertGetId([
            'user_id' => $validated['user_id'],
            'module' => $validated['module'],
            'access_level' => $validated['access_level'],
            'expires_at' => now()->addHours($validated['hours']),
            'granted_by' => $request->user()->id,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        AuditLogger::record('rbac.temporary_granted', 'users', $request->user(), 'TemporaryPermission', $id, $validated, $request);

        return response()->json(['id' => $id, 'message' => 'Hak akses sementara berhasil diberikan.'], 201);
    }

    public function listRoleChangeRequests(): JsonResponse
    {
        $rows = DB::table('permission_change_requests')
            ->orderByDesc('id')
            ->limit(50)
            ->get();

        return response()->json(['requests' => $rows]);
    }

    public function requestRoleChange(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'requested_role' => ['required', 'in:super_admin,owner,admin_gudang,purchasing,sales,finance'],
            'reason' => ['required', 'string', 'max:255'],
        ]);

        $id = DB::table('permission_change_requests')->insertGetId([
            'user_id' => $validated['user_id'],
            'requested_role' => $validated['requested_role'],
            'reason' => $validated['reason'],
            'status' => 'pending',
            'requested_by' => $request->user()->id,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        AuditLogger::record('rbac.role_change_requested', 'users', $request->user(), 'PermissionChangeRequest', $id, $validated, $request);

        return response()->json(['id' => $id, 'status' => 'pending'], 201);
    }

    public function reviewRoleChange(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'approve' => ['required', 'boolean'],
        ]);

        $row = DB::table('permission_change_requests')->where('id', $id)->first();
        if (!$row || $row->status !== 'pending') {
            return response()->json(['message' => 'Permintaan perubahan peran tidak ditemukan atau sudah diproses.'], 404);
        }

        if ((int) $row->requested_by === (int) $request->user()->id) {
            return response()->json(['message' => 'Maker-Checker: pembuat permintaan tidak boleh menyetujui sendiri.'], 422);
        }

        $status = $validated['approve'] ? 'approved' : 'rejected';
        DB::table('permission_change_requests')->where('id', $id)->update([
            'status' => $status,
            'reviewed_by' => $request->user()->id,
            'reviewed_at' => now(),
            'updated_at' => now(),
        ]);

        if ($validated['approve']) {
            $target = User::find($row->user_id);
            if ($target) {
                $target->update([
                    'role' => $row->requested_role,
                    'role_label' => RbacMatrix::labelFor($row->requested_role),
                ]);
            }
        }

        AuditLogger::record('rbac.role_change_reviewed', 'users', $request->user(), 'PermissionChangeRequest', $id, ['status' => $status], $request);

        return response()->json(['id' => $id, 'status' => $status]);
    }

    public function accessReviews(Request $request): JsonResponse
    {
        if ($request->isMethod('post')) {
            $validated = $request->validate([
                'notes' => ['nullable', 'string', 'max:255'],
            ]);
            $totalUsers = User::count();
            $id = DB::table('access_reviews')->insertGetId([
                'reviewer_id' => $request->user()->id,
                'total_users_reviewed' => $totalUsers,
                'notes' => $validated['notes'] ?? 'Tinjauan hak akses berkala 6 peran RBAC selesai.',
                'reviewed_at' => now(),
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            AuditLogger::record('rbac.access_review_completed', 'users', $request->user(), 'AccessReview', $id, [
                'total_users' => $totalUsers,
            ], $request);

            return response()->json(['id' => $id, 'total_users_reviewed' => $totalUsers], 201);
        }

        $reviews = DB::table('access_reviews')->orderByDesc('id')->limit(20)->get();

        return response()->json(['reviews' => $reviews]);
    }

    public function systemMonitoring(): JsonResponse
    {
        return response()->json([
            'error_logs' => DB::table('error_logs')->orderByDesc('id')->limit(20)->get(),
            'slow_queries' => DB::table('slow_query_logs')->orderByDesc('id')->limit(20)->get(),
            'email_outbox' => DB::table('email_outbox')->orderByDesc('id')->limit(20)->get(),
            'audit_archive_count' => DB::table('audit_logs_archive')->count(),
        ]);
    }

    public function queueOutboxEmail(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'recipient' => ['required', 'email'],
            'subject' => ['required', 'string', 'max:200'],
            'body' => ['required', 'string', 'max:2000'],
        ]);

        $id = DB::table('email_outbox')->insertGetId([
            'recipient' => $validated['recipient'],
            'subject' => $validated['subject'],
            'body' => $validated['body'],
            'status' => 'queued',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        ProcessEmailOutboxJob::dispatch($id);

        return response()->json(['id' => $id, 'status' => 'queued'], 201);
    }

    public function publicHolidaysCached(): JsonResponse
    {
        $data = Cache::remember('public_holidays_id_2026', 3600, function () {
            try {
                $res = Http::timeout(3)->get('https://date.nager.at/api/v3/PublicHolidays/2026/ID');
                if ($res->ok()) {
                    return ['source' => 'nager.at', 'holidays' => array_slice($res->json() ?? [], 0, 5)];
                }
            } catch (\Throwable) {
                // fallback offline
            }

            return [
                'source' => 'local_fallback',
                'holidays' => [
                    ['date' => '2026-01-01', 'localName' => 'Tahun Baru 2026'],
                    ['date' => '2026-08-17', 'localName' => 'Hari Kemerdekaan RI'],
                ],
            ];
        });

        return response()->json($data);
    }
}
