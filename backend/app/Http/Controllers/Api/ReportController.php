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
}
