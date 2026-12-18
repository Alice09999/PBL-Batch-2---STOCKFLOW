<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReservationDiscountController extends Controller
{
    public function listReservations(): JsonResponse
    {
        $items = DB::table('stock_reservations')
            ->orderByDesc('id')
            ->limit(50)
            ->get();

        return response()->json(['reservations' => $items]);
    }

    public function createReservation(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_id' => ['required', 'exists:products,id'],
            'qty' => ['required', 'integer', 'min:1'],
            'minutes' => ['sometimes', 'integer', 'min:5', 'max:1440'],
            'notes' => ['nullable', 'string', 'max:200'],
        ]);

        $product = Product::findOrFail($validated['product_id']);
        $activeReserved = (int) DB::table('stock_reservations')
            ->where('product_id', $product->id)
            ->where('status', 'active')
            ->where('expires_at', '>', now())
            ->sum('qty');

        $available = $product->stock_qty - $activeReserved;
        if ($validated['qty'] > $available) {
            return response()->json([
                'message' => "Stok tersedia tidak mencukupi (tersedia {$available} unit setelah dikurangi reservasi aktif).",
            ], 422);
        }

        $minutes = (int) ($validated['minutes'] ?? 60);
        $id = DB::table('stock_reservations')->insertGetId([
            'product_id' => $product->id,
            'warehouse_id' => $product->warehouse_id,
            'qty' => $validated['qty'],
            'reserved_by' => $request->user()->id,
            'expires_at' => now()->addMinutes($minutes),
            'status' => 'active',
            'notes' => $validated['notes'] ?? null,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        AuditLogger::record('stock.reserved', 'persediaan', $request->user(), 'StockReservation', $id, [
            'product_id' => $product->id,
            'qty' => $validated['qty'],
            'minutes' => $minutes,
        ], $request);

        return response()->json(['id' => $id, 'status' => 'active', 'available_after' => $available - $validated['qty']], 201);
    }

    public function releaseReservation(Request $request, int $id): JsonResponse
    {
        $updated = DB::table('stock_reservations')
            ->where('id', $id)
            ->where('status', 'active')
            ->update(['status' => 'released', 'updated_at' => now()]);

        if ($updated === 0) {
            return response()->json(['message' => 'Reservasi aktif tidak ditemukan.'], 404);
        }

        AuditLogger::record('stock.reservation_released', 'persediaan', $request->user(), 'StockReservation', $id, [], $request);

        return response()->json(['id' => $id, 'status' => 'released']);
    }

    public function expireOverdue(): JsonResponse
    {
        $expiredCount = DB::table('stock_reservations')
            ->where('status', 'active')
            ->where('expires_at', '<=', now())
            ->update(['status' => 'expired', 'updated_at' => now()]);

        return response()->json(['expired_count' => $expiredCount]);
    }

    public function listDiscounts(): JsonResponse
    {
        $rules = DB::table('discount_rules')->orderBy('min_amount')->get();

        return response()->json(['discounts' => $rules]);
    }

    public function createDiscount(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'code' => ['required', 'string', 'max:32', 'unique:discount_rules,code'],
            'name' => ['required', 'string', 'max:120'],
            'discount_percent' => ['required', 'numeric', 'min:0.1', 'max:80'],
            'min_amount' => ['required', 'numeric', 'min:0'],
        ]);

        $id = DB::table('discount_rules')->insertGetId([
            'code' => strtoupper(trim($validated['code'])),
            'name' => $validated['name'],
            'discount_percent' => $validated['discount_percent'],
            'min_amount' => $validated['min_amount'],
            'is_active' => true,
            'starts_at' => now()->subMinute(),
            'ends_at' => now()->addMonths(3),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        AuditLogger::record('discount.created', 'pembayaran', $request->user(), 'DiscountRule', $id, $validated, $request);

        return response()->json(['id' => $id, 'code' => strtoupper(trim($validated['code']))], 201);
    }

    public function previewDiscount(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'code' => ['required', 'string'],
            'amount' => ['required', 'numeric', 'min:0'],
        ]);

        $rule = DB::table('discount_rules')
            ->where('code', strtoupper(trim($validated['code'])))
            ->where('is_active', true)
            ->first();

        if (!$rule || (float) $validated['amount'] < (float) $rule->min_amount) {
            return response()->json(['message' => 'Kode diskon tidak berlaku atau nominal belum memenuhi syarat minimum.'], 422);
        }

        $discountAmount = round((float) $validated['amount'] * ((float) $rule->discount_percent / 100), 2);

        return response()->json([
            'code' => $rule->code,
            'discount_percent' => (float) $rule->discount_percent,
            'discount_amount' => $discountAmount,
            'final_amount' => round((float) $validated['amount'] - $discountAmount, 2),
        ]);
    }
}
