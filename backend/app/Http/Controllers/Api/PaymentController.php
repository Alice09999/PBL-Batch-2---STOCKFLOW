<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class PaymentController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 100);
        $query = Payment::query()->with('warehouse:id,name,city');

        if ($direction = $request->query('direction')) {
            if ($direction !== 'all') {
                $query->where('direction', $direction);
            }
        }

        if ($status = $request->query('status')) {
            if ($status !== 'all') {
                $query->where('status', $status);
            }
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $like = '%' . strtolower($search) . '%';
            $query->where(function ($q) use ($like) {
                $q->whereRaw('LOWER(invoice_no) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(party_name) LIKE ?', [$like]);
            });
        }

        $summary = Payment::query()
            ->select(
                DB::raw("COALESCE(SUM(CASE WHEN direction = 'receivable' AND status != 'paid' THEN total_amount - paid_amount ELSE 0 END), 0) as total_receivable_outstanding"),
                DB::raw("COALESCE(SUM(CASE WHEN direction = 'payable' AND status != 'paid' THEN total_amount - paid_amount ELSE 0 END), 0) as total_payable_outstanding"),
                DB::raw("COALESCE(SUM(CASE WHEN status = 'overdue' THEN total_amount - paid_amount ELSE 0 END), 0) as total_overdue"),
                DB::raw("COALESCE(SUM(paid_amount), 0) as total_settled")
            )
            ->first();

        $paginated = $query->orderBy('due_date')->paginate($perPage);

        return response()->json([
            'summary' => [
                'total_receivable_outstanding' => (float) ($summary->total_receivable_outstanding ?? 0),
                'total_payable_outstanding' => (float) ($summary->total_payable_outstanding ?? 0),
                'total_overdue' => (float) ($summary->total_overdue ?? 0),
                'total_settled' => (float) ($summary->total_settled ?? 0),
            ],
            'data' => $paginated->items(),
            'current_page' => $paginated->currentPage(),
            'last_page' => $paginated->lastPage(),
            'per_page' => $paginated->perPage(),
            'total' => $paginated->total(),
        ]);
    }

    public function markPaid(Request $request, Payment $payment): JsonResponse
    {
        if ($payment->status === 'paid') {
            return response()->json(['message' => 'Faktur sudah berstatus lunas.'], 422);
        }

        $validated = $request->validate([
            'payment_method' => ['required', 'string', 'max:40'],
            'amount' => ['nullable', 'numeric', 'min:1'],
        ]);

        $remaining = (float) $payment->total_amount - (float) $payment->paid_amount;
        $payNow = isset($validated['amount']) ? (float) $validated['amount'] : $remaining;

        if ($payNow > $remaining + 0.01) {
            return response()->json([
                'message' => 'Nominal pembayaran melebihi sisa tagihan faktur.',
            ], 422);
        }

        $newPaid = min((float) $payment->total_amount, (float) $payment->paid_amount + $payNow);
        $isFullyPaid = $newPaid >= ((float) $payment->total_amount - 0.01);

        $payment->update([
            'paid_amount' => $newPaid,
            'status' => $isFullyPaid ? 'paid' : 'partial',
            'payment_method' => $validated['payment_method'],
            'paid_at' => $isFullyPaid ? now() : null,
        ]);

        Cache::flush();

        AuditLogger::record(
            $isFullyPaid ? 'payment.settled' : 'payment.partial_paid',
            'pembayaran',
            $request->user(),
            'Payment',
            $payment->id,
            [
                'invoice_no' => $payment->invoice_no,
                'direction' => $payment->direction,
                'paid_now' => $payNow,
                'total_paid' => $newPaid,
                'status' => $payment->status,
                'payment_method' => $payment->payment_method,
            ],
            $request
        );

        return response()->json($payment->load('warehouse:id,name,city'));
    }
}
