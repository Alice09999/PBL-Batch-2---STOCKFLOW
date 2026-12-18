<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ApprovalRequest;
use App\Models\AuditLog;
use App\Models\Payment;
use App\Models\Product;
use App\Models\Warehouse;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function executive(Request $request): JsonResponse
    {
        $report = Cache::remember('executive_report_summary', 60, function () {
            $warehouses = Warehouse::query()
                ->leftJoin('products', function ($join) {
                    $join->on('warehouses.id', '=', 'products.warehouse_id')
                        ->whereNull('products.deleted_at');
                })
                ->groupBy('warehouses.id', 'warehouses.name', 'warehouses.city', 'warehouses.capacity_units')
                ->select(
                    'warehouses.id',
                    'warehouses.name',
                    'warehouses.city',
                    'warehouses.capacity_units',
                    DB::raw('COUNT(products.id) as sku_count'),
                    DB::raw('COALESCE(SUM(products.stock_qty), 0) as total_units'),
                    DB::raw('COALESCE(SUM(products.stock_qty * products.unit_price), 0) as stock_value'),
                    DB::raw('SUM(CASE WHEN products.stock_qty <= products.min_stock THEN 1 ELSE 0 END) as low_stock_count')
                )
                ->orderBy('warehouses.id')
                ->get();

            $categories = Product::query()
                ->groupBy('category')
                ->select(
                    'category',
                    DB::raw('COUNT(*) as sku_count'),
                    DB::raw('COALESCE(SUM(stock_qty), 0) as total_units'),
                    DB::raw('COALESCE(SUM(stock_qty * unit_price), 0) as stock_value')
                )
                ->orderByDesc('stock_value')
                ->get();

            $approvalsByType = ApprovalRequest::query()
                ->groupBy('type', 'status')
                ->select('type', 'status', DB::raw('COUNT(*) as total'), DB::raw('COALESCE(SUM(amount), 0) as total_amount'))
                ->get();

            $paymentStats = Payment::query()
                ->groupBy('direction', 'status')
                ->select('direction', 'status', DB::raw('COUNT(*) as count'), DB::raw('COALESCE(SUM(total_amount - paid_amount), 0) as outstanding'))
                ->get();

            return [
                'generated_at' => now('UTC')->toIso8601String(),
                'warehouses' => $warehouses,
                'categories' => $categories,
                'approvals_by_type' => $approvalsByType,
                'payment_stats' => $paymentStats,
                'audit_total_records' => AuditLog::count(),
            ];
        });

        AuditLogger::record(
            'report.executive.viewed',
            'laporan',
            $request->user(),
            'Report',
            'executive',
            [],
            $request
        );

        return response()->json($report);
    }

    public function dailySummaries(): JsonResponse
    {
        $today = now()->toDateString();
        $rows = DB::table('daily_stock_summaries')
            ->where('summary_date', $today)
            ->orderBy('warehouse_id')
            ->get();

        if ($rows->isEmpty() && DB::getDriverName() === 'pgsql') {
            DB::statement('CALL sp_refresh_daily_summary_cursor()');
            $rows = DB::table('daily_stock_summaries')
                ->where('summary_date', $today)
                ->orderBy('warehouse_id')
                ->get();
        }

        return response()->json(['summary_date' => $today, 'summaries' => $rows]);
    }

    public function favorites(Request $request): JsonResponse
    {
        $items = DB::table('user_favorites')
            ->where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get()
            ->map(function ($row) {
                $row->filters = json_decode((string) $row->filters_json, true);
                return $row;
            });

        return response()->json(['favorites' => $items]);
    }

    public function saveFavorite(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'module' => ['sometimes', 'string', 'max:40'],
            'filters' => ['required', 'array'],
        ]);

        $id = DB::table('user_favorites')->insertGetId([
            'user_id' => $request->user()->id,
            'name' => $validated['name'],
            'module' => $validated['module'] ?? 'reports',
            'filters_json' => json_encode($validated['filters']),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return response()->json(['id' => $id, 'name' => $validated['name']], 201);
    }

    public function deleteFavorite(Request $request, int $id): JsonResponse
    {
        $deleted = DB::table('user_favorites')
            ->where('id', $id)
            ->where('user_id', $request->user()->id)
            ->delete();

        if ($deleted === 0) {
            return response()->json(['message' => 'Favorit tidak ditemukan.'], 404);
        }

        return response()->json(['message' => 'Favorit dihapus.']);
    }

    public function windowAnalytics(Request $request): JsonResponse
    {
        if (DB::getDriverName() === 'pgsql') {
            $rows = DB::select(<<<'SQL'
                SELECT
                    warehouse_id,
                    sku,
                    name,
                    (stock_qty * unit_price) AS asset_value,
                    SUM(stock_qty * unit_price) OVER (PARTITION BY warehouse_id ORDER BY id) AS running_warehouse_value,
                    LAG(stock_qty) OVER (PARTITION BY warehouse_id ORDER BY id) AS prev_sku_qty
                FROM products
                WHERE deleted_at IS NULL
                ORDER BY warehouse_id, id
                LIMIT 50
            SQL);
        } else {
            $rows = [];
        }

        $user = $request->user();
        $maskedEmail = $user->role === 'super_admin'
            ? $user->email
            : preg_replace('/(^.).*(@.*$)/', '$1***$2', $user->email);

        return response()->json([
            'requested_by_masked' => $maskedEmail,
            'window_rows' => $rows,
        ]);
    }
}
