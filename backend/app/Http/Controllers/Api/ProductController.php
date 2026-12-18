<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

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
            $query->where(function ($q) use ($like, $search) {
                $q->whereRaw('LOWER(sku) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(name) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(COALESCE(supplier_name, \'\')) LIKE ?', [$like]);
                if (DB::getDriverName() === 'pgsql') {
                    $q->orWhereRaw(
                        "to_tsvector('simple', coalesce(sku, '') || ' ' || coalesce(name, '') || ' ' || coalesce(category, '') || ' ' || coalesce(supplier_name, '')) @@ plainto_tsquery('simple', ?)",
                        [$search]
                    );
                }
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

    public function importCsv(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'csv_text' => ['required', 'string', 'max:200000'],
        ]);

        $lines = preg_split('/\r\n|\r|\n/', trim($validated['csv_text'])) ?: [];
        if (count($lines) < 2) {
            return response()->json(['message' => 'CSV minimal berisi header dan 1 baris data.'], 422);
        }

        $header = array_map(fn ($h) => strtolower(trim($h)), str_getcsv(array_shift($lines)));
        $imported = 0;
        $errors = [];

        foreach ($lines as $idx => $line) {
            if (trim($line) === '') {
                continue;
            }
            $rowNum = $idx + 2;
            $cols = str_getcsv($line);
            if (count($cols) !== count($header)) {
                $errors[] = ['row' => $rowNum, 'reason' => 'Jumlah kolom tidak sesuai header.'];
                continue;
            }
            $row = array_combine($header, array_map('trim', $cols));
            $validator = Validator::make($row, [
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

            if ($validator->fails()) {
                $errors[] = ['row' => $rowNum, 'sku' => $row['sku'] ?? '-', 'reason' => $validator->errors()->first()];
                continue;
            }

            Product::create($validator->validated());
            $imported++;
        }

        Cache::flush();
        AuditLogger::record('product.bulk_imported', 'produk', $request->user(), 'Product', null, [
            'imported' => $imported,
            'error_count' => count($errors),
        ], $request);

        return response()->json([
            'imported' => $imported,
            'error_count' => count($errors),
            'errors' => $errors,
            'message' => "Impor selesai: {$imported} produk berhasil ditambahkan, " . count($errors) . ' baris gagal.',
        ]);
    }

    public function references(): JsonResponse
    {
        return response()->json([
            'categories' => DB::table('reference_categories')->orderBy('name')->get(),
            'units' => DB::table('reference_units')->orderBy('name')->get(),
        ]);
    }

    public function update(Request $request, Product $product): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['sometimes', 'string', 'max:180'],
            'stock_qty' => ['sometimes', 'integer', 'min:0'],
            'min_stock' => ['sometimes', 'integer', 'min:0'],
            'unit_price' => ['sometimes', 'numeric', 'min:0'],
        ]);

        $nextVersion = (int) DB::table('product_versions')->where('product_id', $product->id)->max('version_no') + 1;
        DB::table('product_versions')->insert([
            'product_id' => $product->id,
            'version_no' => $nextVersion,
            'snapshot_json' => json_encode($product->only(['sku', 'name', 'category', 'warehouse_id', 'stock_qty', 'min_stock', 'unit', 'unit_price'])),
            'changed_by' => $request->user()->id,
            'created_at' => now(),
        ]);

        $product->update($validated);
        Cache::flush();

        return response()->json(['product' => $product, 'saved_version' => $nextVersion]);
    }

    public function versions(Product $product): JsonResponse
    {
        $versions = DB::table('product_versions')
            ->where('product_id', $product->id)
            ->orderByDesc('version_no')
            ->get()
            ->map(function ($v) {
                $v->snapshot = json_decode((string) $v->snapshot_json, true);
                return $v;
            });

        return response()->json(['versions' => $versions]);
    }

    public function restoreVersion(Request $request, Product $product, int $versionNo): JsonResponse
    {
        $ver = DB::table('product_versions')
            ->where('product_id', $product->id)
            ->where('version_no', $versionNo)
            ->first();

        if (!$ver) {
            return response()->json(['message' => 'Versi tidak ditemukan.'], 404);
        }

        $snap = json_decode((string) $ver->snapshot_json, true) ?? [];
        $product->update(array_intersect_key($snap, array_flip(['name', 'stock_qty', 'min_stock', 'unit_price'])));
        Cache::flush();

        return response()->json(['message' => "Produk dipulihkan ke versi {$versionNo}.", 'product' => $product]);
    }

    public function warehouseHierarchy(): JsonResponse
    {
        if (DB::getDriverName() === 'pgsql') {
            $rows = DB::select(<<<'SQL'
                WITH RECURSIVE wh_tree AS (
                    SELECT id, name, city, capacity_units, parent_warehouse_id, 0 AS depth
                    FROM warehouses
                    WHERE parent_warehouse_id IS NULL
                    UNION ALL
                    SELECT w.id, w.name, w.city, w.capacity_units, w.parent_warehouse_id, t.depth + 1
                    FROM warehouses w
                    INNER JOIN wh_tree t ON w.parent_warehouse_id = t.id
                )
                SELECT * FROM wh_tree ORDER BY depth, id
            SQL);

            return response()->json(['hierarchy' => $rows]);
        }

        return response()->json(['hierarchy' => DB::table('warehouses')->get()]);
    }
}
