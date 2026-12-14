<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class Product extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'sku',
        'name',
        'category',
        'warehouse_id',
        'stock_qty',
        'min_stock',
        'unit',
        'unit_price',
        'supplier_name',
    ];

    protected function casts(): array
    {
        return [
            'stock_qty' => 'integer',
            'min_stock' => 'integer',
            'unit_price' => 'decimal:2',
        ];
    }

    public function warehouse(): BelongsTo
    {
        return $this->belongsTo(Warehouse::class, 'warehouse_id');
    }
}
