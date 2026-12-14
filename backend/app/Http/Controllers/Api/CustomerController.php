<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class CustomerController extends Controller
{
    public function index(): JsonResponse
    {
        $customers = Payment::query()
            ->where('direction', 'receivable')
            ->groupBy('party_name')
            ->select(
                'party_name as name',
                DB::raw('COUNT(*) as invoice_count'),
                DB::raw('COALESCE(SUM(total_amount), 0) as total_billed'),
                DB::raw('COALESCE(SUM(paid_amount), 0) as total_paid'),
                DB::raw("COALESCE(SUM(CASE WHEN status != 'paid' THEN total_amount - paid_amount ELSE 0 END), 0) as outstanding_ar"),
                DB::raw("SUM(CASE WHEN status = 'overdue' THEN 1 ELSE 0 END) as overdue_count")
            )
            ->orderByDesc('total_billed')
            ->get()
            ->map(function ($row) {
                return [
                    'name' => $row->name,
                    'invoice_count' => (int) $row->invoice_count,
                    'total_billed' => (float) $row->total_billed,
                    'total_paid' => (float) $row->total_paid,
                    'outstanding_ar' => (float) $row->outstanding_ar,
                    'overdue_count' => (int) $row->overdue_count,
                ];
            })
            ->values();

        return response()->json(['customers' => $customers]);
    }
}
