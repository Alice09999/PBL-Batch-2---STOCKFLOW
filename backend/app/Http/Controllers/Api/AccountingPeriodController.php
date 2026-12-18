<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AccountingPeriodController extends Controller
{
    public function index(): JsonResponse
    {
        $periods = DB::table('accounting_periods')
            ->orderByDesc('period_ym')
            ->get();

        return response()->json(['periods' => $periods]);
    }

    public function close(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'period_ym' => ['required', 'regex:/^\d{4}-\d{2}$/'],
            'notes' => ['nullable', 'string', 'max:255'],
        ]);

        $user = $request->user();
        DB::table('accounting_periods')->updateOrInsert(
            ['period_ym' => $validated['period_ym']],
            [
                'is_closed' => true,
                'closed_by' => $user?->id,
                'closed_at' => now(),
                'notes' => $validated['notes'] ?? 'Ditutup oleh ' . ($user?->name ?? 'System'),
                'updated_at' => now(),
                'created_at' => now(),
            ]
        );

        AuditLogger::record('period.closed', 'reports', $user, 'AccountingPeriod', null, [
            'period_ym' => $validated['period_ym'],
        ], $request);

        return response()->json([
            'message' => "Periode {$validated['period_ym']} berhasil ditutup (terkunci).",
            'period_ym' => $validated['period_ym'],
        ]);
    }

    public function reopen(Request $request, string $periodYm): JsonResponse
    {
        $updated = DB::table('accounting_periods')
            ->where('period_ym', $periodYm)
            ->update([
                'is_closed' => false,
                'updated_at' => now(),
            ]);

        if ($updated === 0) {
            return response()->json(['message' => 'Periode tidak ditemukan.'], 404);
        }

        AuditLogger::record('period.reopened', 'reports', $request->user(), 'AccountingPeriod', null, [
            'period_ym' => $periodYm,
        ], $request);

        return response()->json(['message' => "Periode {$periodYm} dibuka kembali."]);
    }
}
