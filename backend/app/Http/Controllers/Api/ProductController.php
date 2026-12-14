<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class ProductController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 100);
        $query = Product::query()->with('warehouse:id,name,city');

        if ($request->boolean('trashed')) {
            $query->onlyTrashed();
        }

        if ($warehouseId = $request->query('warehouse_id')) {
            if ($warehouseId !== 'all') {
                $query->where('warehouse_id', $warehouseId);
            }
        }

        if ($category = $request->query('category')) {
            if ($category !== 'all') {
                $query->where('category', $category);
            }
        }

        if ($request->boolean('low_stock')) {
            $query->whereColumn('stock_qty', '<=', 'min_stock');
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $like = '%' . strtolower($search) . '%';
            $query->where(function ($q) use ($like) {
                $q->whereRaw('LOWER(sku) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(name) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(COALESCE(supplier_name, \'\')) LIKE ?', [$like]);
            });
        }

        return response()->json(
            $query->orderBy('id')->paginate($perPage)
        );
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'sku' => ['required', 'string', 'max:40', 'unique:products,sku'],
            'name' => ['required', 'string', 'max:180'],
            'category' => ['required', 'string', 'max:80'],
            'warehouse_id' => ['required', 'exists:warehouses,id'],
            'stock_qty' => ['required', 'integer', 'min:0'],
            'min_stock' => ['required', 'integer', 'min:0'],
            'unit' => ['required', 'string', 'max:24'],
            'unit_price' => ['required', 'numeric', 'min:0'],
            'supplier_name' => ['nullable', 'string', 'max:140'],
        ]);

        $product = Product::create($validated);
        Cache::flush();

        AuditLogger::record(
            'product.created',
            'produk',
            $request->user(),
            'Product',
            $product->id,
            $product->only(['sku', 'name', 'warehouse_id', 'stock_qty', 'unit_price']),
            $request
        );

        return response()->json($product, 201);
    }

    public function destroy(Request $request, Product $product): JsonResponse
    {
        $product->delete();
        Cache::flush();

        AuditLogger::record(
            'product.soft_deleted',
            'produk',
            $request->user(),
            'Product',
            $product->id,
            ['sku' => $product->sku, 'name' => $product->name],
            $request
        );

        return response()->json(['message' => 'Produk dipindahkan ke arsip pemulihan (soft delete).']);
    }

    public function restore(Request $request, int $id): JsonResponse
    {
        $product = Product::onlyTrashed()->findOrFail($id);
        $product->restore();
        Cache::flush();

        AuditLogger::record(
            'product.restored',
            'produk',
            $request->user(),
            'Product',
            $product->id,
            ['sku' => $product->sku, 'name' => $product->name],
            $request
        );

        return response()->json(['message' => 'Produk berhasil dipulihkan.', 'product' => $product]);
    }
}
