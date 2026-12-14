<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Models\Product;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class SupplierController extends Controller
{
    public function index(): JsonResponse
    {
        $productSuppliers = Product::query()
            ->whereNotNull('supplier_name')
            ->groupBy('supplier_name')
            ->select(
                'supplier_name',
                DB::raw('COUNT(*) as sku_count'),
                DB::raw('COALESCE(SUM(stock_qty), 0) as total_units'),
                DB::raw('SUM(CASE WHEN stock_qty <= min_stock THEN 1 ELSE 0 END) as low_stock_sku')
            )
            ->orderBy('supplier_name')
            ->get();

        $payableBySupplier = Payment::query()
            ->where('direction', 'payable')
            ->where('status', '!=', 'paid')
            ->groupBy('party_name')
            ->select('party_name', DB::raw('COALESCE(SUM(total_amount - paid_amount), 0) as outstanding_ap'))
            ->pluck('outstanding_ap', 'party_name');

        $suppliers = $productSuppliers->map(function ($row) use ($payableBySupplier) {
            return [
                'name' => $row->supplier_name,
                'sku_count' => (int) $row->sku_count,
                'total_units' => (int) $row->total_units,
                'low_stock_sku' => (int) $row->low_stock_sku,
                'outstanding_ap' => (float) ($payableBySupplier[$row->supplier_name] ?? 0),
            ];
        })->values();

        return response()->json(['suppliers' => $suppliers]);
    }
}
