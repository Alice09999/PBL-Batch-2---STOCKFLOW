<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ApprovalRequest;
use App\Models\Product;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $items = [];

        // 1. Pending approvals relevant to approver roles
        if (in_array($user->role, ['super_admin', 'owner', 'admin_gudang', 'finance'], true)) {
            $approvalQuery = ApprovalRequest::query()->where('status', 'pending_approval');
            if ($user->role === 'admin_gudang') {
                $approvalQuery->where('type', 'transfer');
            } elseif ($user->role === 'finance') {
                $approvalQuery->where('type', 'retur');
            }

            $pendingCount = $approvalQuery->count();
            if ($pendingCount > 0) {
                $items[] = [
                    'id' => 'pending-approvals',
                    'severity' => 'warning',
                    'title' => "{$pendingCount} Pengajuan Menunggu Persetujuan",
                    'detail' => 'Tinjau dokumen pada menu Persetujuan Bisnis.',
                    'tab' => 'approvals',
                ];
            }
        }

        // 2. Low-stock alerts (using PostgreSQL fn_stock_health_status when pgsql)
        if (in_array($user->role, ['super_admin', 'admin_gudang', 'purchasing'], true)) {
            $lowCount = Product::query()->whereColumn('stock_qty', '<=', 'min_stock')->count();
            if ($lowCount > 0) {
                $items[] = [
                    'id' => 'low-stock',
                    'severity' => 'warning',
                    'title' => "{$lowCount} SKU Berstatus Stok Menipis / Kritis",
                    'detail' => 'Periksa Data Produk untuk restock atau penyesuaian.',
                    'tab' => 'products',
                ];
            }
        }

        // 3. Overdue invoices from PostgreSQL View v_outstanding_payments
        if (in_array($user->role, ['super_admin', 'owner', 'finance', 'sales'], true)) {
            $overdueCount = DB::getDriverName() === 'pgsql'
                ? DB::table('v_outstanding_payments')->where('status', 'overdue')->count()
                : DB::table('payments')->whereNull('deleted_at')->where('status', 'overdue')->count();

            if ($overdueCount > 0) {
                $items[] = [
                    'id' => 'overdue-payments',
                    'severity' => 'danger',
                    'title' => "{$overdueCount} Faktur Jatuh Tempo (Overdue)",
                    'detail' => 'Segera tindak lanjuti penagihan / pelunasan.',
                    'tab' => 'payments',
                ];
            }
        }

        return response()->json([
            'count' => count($items),
            'notifications' => $items,
        ]);
    }
}
