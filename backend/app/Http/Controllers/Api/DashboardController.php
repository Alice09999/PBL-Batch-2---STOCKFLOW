<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ApprovalRequest;
use App\Models\AuditLog;
use App\Models\Payment;
use App\Models\Product;
use App\Models\Warehouse;
use App\Services\BackupService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function summary(Request $request): JsonResponse
    {
        $warehouseId = $request->query('warehouse_id', 'all');
        $cacheKey = "dashboard_summary_{$warehouseId}";

        $data = Cache::remember($cacheKey, 60, function () use ($warehouseId) {
            $productQuery = Product::query();
            $approvalQuery = ApprovalRequest::query();

            if ($warehouseId !== 'all') {
                $productQuery->where('warehouse_id', $warehouseId);
                $approvalQuery->where('warehouse_id', $warehouseId);
            }

            $productAgg = (clone $productQuery)
                ->selectRaw('COUNT(*) as total_sku')
                ->selectRaw('COALESCE(SUM(stock_qty), 0) as total_units')
                ->selectRaw('COALESCE(SUM(stock_qty * unit_price), 0) as total_stock_value')
                ->selectRaw('SUM(CASE WHEN stock_qty <= min_stock THEN 1 ELSE 0 END) as low_stock_count')
                ->first();

            $approvalCounts = (clone $approvalQuery)
                ->select('status', DB::raw('COUNT(*) as total'))
                ->groupBy('status')
                ->pluck('total', 'status');

            $warehouseApprovalCounts = (clone $approvalQuery)
                ->whereIn('type', ['transfer', 'retur'])
                ->select('status', DB::raw('COUNT(*) as total'))
                ->groupBy('status')
                ->pluck('total', 'status');

            $poApprovalCounts = (clone $approvalQuery)
                ->where('type', 'po')
                ->select('status', DB::raw('COUNT(*) as total'))
                ->groupBy('status')
                ->pluck('total', 'status');

            $returApprovalCounts = (clone $approvalQuery)
                ->where('type', 'retur')
                ->select('status', DB::raw('COUNT(*) as total'))
                ->groupBy('status')
                ->pluck('total', 'status');

            $payableOutstanding = (float) Payment::query()
                ->where('direction', 'payable')
                ->where('status', '!=', 'paid')
                ->when($warehouseId !== 'all', fn ($q) => $q->where('warehouse_id', $warehouseId))
                ->sum(DB::raw('total_amount - paid_amount'));

            $receivableOutstanding = (float) Payment::query()
                ->where('direction', 'receivable')
                ->where('status', '!=', 'paid')
                ->when($warehouseId !== 'all', fn ($q) => $q->where('warehouse_id', $warehouseId))
                ->sum(DB::raw('total_amount - paid_amount'));

            $overdueOutstanding = (float) Payment::query()
                ->where('status', 'overdue')
                ->when($warehouseId !== 'all', fn ($q) => $q->where('warehouse_id', $warehouseId))
                ->sum(DB::raw('total_amount - paid_amount'));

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
                    DB::raw('COALESCE(SUM(products.stock_qty * products.unit_price), 0) as stock_value')
                )
                ->orderBy('warehouses.id')
                ->get();

            return [
                'total_sku' => (int) ($productAgg->total_sku ?? 0),
                'total_units' => (int) ($productAgg->total_units ?? 0),
                'total_stock_value' => (float) ($productAgg->total_stock_value ?? 0),
                'low_stock_count' => (int) ($productAgg->low_stock_count ?? 0),
                'approvals' => [
                    'draft' => (int) ($approvalCounts['draft'] ?? 0),
                    'pending_approval' => (int) ($approvalCounts['pending_approval'] ?? 0),
                    'approved' => (int) ($approvalCounts['approved'] ?? 0),
                    'rejected' => (int) ($approvalCounts['rejected'] ?? 0),
                ],
                'warehouse_approvals' => [
                    'pending_approval' => (int) ($warehouseApprovalCounts['pending_approval'] ?? 0),
                    'approved' => (int) ($warehouseApprovalCounts['approved'] ?? 0),
                ],
                'po_approvals' => [
                    'pending_approval' => (int) ($poApprovalCounts['pending_approval'] ?? 0),
                    'approved' => (int) ($poApprovalCounts['approved'] ?? 0),
                ],
                'retur_approvals' => [
                    'pending_approval' => (int) ($returApprovalCounts['pending_approval'] ?? 0),
                    'approved' => (int) ($returApprovalCounts['approved'] ?? 0),
                ],
                'payable_outstanding' => $payableOutstanding,
                'receivable_outstanding' => $receivableOutstanding,
                'overdue_outstanding' => $overdueOutstanding,
                'audit_log_count' => AuditLog::count(),
                'backup_count' => count(app(BackupService::class)->listBackups()),
                'warehouses' => $warehouses,
                'cached_at' => now('UTC')->toIso8601String(),
            ];
        });

        return response()->json($data);
    }
}
