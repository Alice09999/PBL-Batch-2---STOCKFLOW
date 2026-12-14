<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\StockMovement;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class StockMovementController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 100);
        $query = StockMovement::query()->with([
            'product:id,sku,name,unit',
            'warehouse:id,name,city',
            'recorder:id,name,role_label',
        ]);

        if ($type = $request->query('movement_type')) {
            if ($type !== 'all') {
                $query->where('movement_type', $type);
            }
        }

        if ($warehouseId = $request->query('warehouse_id')) {
            if ($warehouseId !== 'all') {
                $query->where('warehouse_id', $warehouseId);
            }
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $like = '%' . strtolower($search) . '%';
            $query->where(function ($q) use ($like) {
                $q->whereRaw('LOWER(reference_no) LIKE ?', [$like])
                    ->orWhereHas('product', function ($pq) use ($like) {
                        $pq->whereRaw('LOWER(sku) LIKE ?', [$like])
                            ->orWhereRaw('LOWER(name) LIKE ?', [$like]);
                    });
            });
        }

        return response()->json(
            $query->orderByDesc('id')->paginate($perPage)
        );
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'movement_type' => ['required', 'in:inbound,outbound,opname'],
            'product_id' => ['required', 'exists:products,id'],
            'qty' => ['required', 'integer', 'min:0'],
            'notes' => ['nullable', 'string', 'max:500'],
        ]);

        $type = $validated['movement_type'];
        $qtyInput = (int) $validated['qty'];

        if (in_array($type, ['inbound', 'outbound'], true) && $qtyInput < 1) {
            return response()->json(['message' => 'Jumlah barang masuk/keluar minimal 1 unit.'], 422);
        }

        $movement = DB::transaction(function () use ($validated, $type, $qtyInput, $request) {
            /** @var Product $product */
            $product = Product::query()->lockForUpdate()->findOrFail($validated['product_id']);
            $before = (int) $product->stock_qty;

            if ($type === 'inbound') {
                $change = $qtyInput;
                $after = $before + $qtyInput;
                $prefix = 'GRN';
            } elseif ($type === 'outbound') {
                if ($qtyInput > $before) {
                    abort(422, "Stok {$product->sku} tidak mencukupi (tersedia: {$before} {$product->unit}).");
                }
                $change = -$qtyInput;
                $after = $before - $qtyInput;
                $prefix = 'DO';
            } else {
                // opname: qtyInput is actual physical stock counted
                $after = $qtyInput;
                $change = $after - $before;
                $prefix = 'OPN';
            }

            $product->update(['stock_qty' => $after]);

            $ref = sprintf('%s-%s-%s', $prefix, now()->format('Ym'), strtoupper(Str::random(5)));

            $record = StockMovement::create([
                'reference_no' => $ref,
                'movement_type' => $type,
                'product_id' => $product->id,
                'warehouse_id' => $product->warehouse_id,
                'qty_before' => $before,
                'qty_change' => $change,
                'qty_after' => $after,
                'notes' => $validated['notes'] ?? null,
                'recorded_by' => $request->user()->id,
            ]);

            AuditLogger::record(
                "stock.{$type}",
                'persediaan',
                $request->user(),
                'Product',
                $product->id,
                [
                    'reference_no' => $ref,
                    'sku' => $product->sku,
                    'qty_before' => $before,
                    'qty_change' => $change,
                    'qty_after' => $after,
                ],
                $request
            );

            return $record;
        });

        Cache::flush();

        return response()->json(
            $movement->load(['product:id,sku,name,unit', 'warehouse:id,name,city', 'recorder:id,name,role_label']),
            201
        );
    }
}
