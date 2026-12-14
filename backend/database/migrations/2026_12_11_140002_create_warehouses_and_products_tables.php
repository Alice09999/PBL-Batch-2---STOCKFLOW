<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('warehouses', function (Blueprint $table) {
            $table->string('id', 32)->primary();
            $table->string('name', 120);
            $table->string('city', 80);
            $table->unsignedInteger('capacity_units')->default(10000);
            $table->timestamps();
        });

        Schema::create('products', function (Blueprint $table) {
            $table->id();
            $table->string('sku', 40)->unique();
            $table->string('name', 180)->index();
            $table->string('category', 80)->index();
            $table->string('warehouse_id', 32)->index();
            $table->unsignedInteger('stock_qty')->default(0);
            $table->unsignedInteger('min_stock')->default(20);
            $table->string('unit', 24)->default('Karton');
            $table->decimal('unit_price', 15, 2)->default(0);
            $table->string('supplier_name', 140)->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->foreign('warehouse_id')->references('id')->on('warehouses')->restrictOnDelete();
            $table->index(['warehouse_id', 'category']);
            $table->index(['warehouse_id', 'stock_qty']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('products');
        Schema::dropIfExists('warehouses');
    }
};
