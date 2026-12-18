<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Fitur 101: Penahanan stok sementara dengan batas waktu
        Schema::create('stock_reservations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->string('warehouse_id', 32);
            $table->unsignedInteger('qty');
            $table->foreignId('reserved_by')->constrained('users')->cascadeOnDelete();
            $table->timestamp('expires_at');
            $table->string('status', 20)->default('active'); // active | released | expired
            $table->string('notes', 200)->nullable();
            $table->timestamps();
        });

        // Fitur 102: Diskon dan promosi yang dapat dikonfigurasi
        Schema::create('discount_rules', function (Blueprint $table) {
            $table->id();
            $table->string('code', 32)->unique();
            $table->string('name', 120);
            $table->decimal('discount_percent', 5, 2);
            $table->decimal('min_amount', 15, 2)->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();
            $table->timestamps();
        });

        $now = now();
        DB::table('discount_rules')->insertOrIgnore([
            [
                'code' => 'GROSIR5',
                'name' => 'Diskon Pembelian Grosir 5%',
                'discount_percent' => 5.00,
                'min_amount' => 10000000,
                'is_active' => true,
                'starts_at' => $now->copy()->subDays(1),
                'ends_at' => $now->copy()->addMonths(6),
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'code' => 'PROMO10',
                'name' => 'Promo Mitra Distributor 10%',
                'discount_percent' => 10.00,
                'min_amount' => 50000000,
                'is_active' => true,
                'starts_at' => $now->copy()->subDays(1),
                'ends_at' => $now->copy()->addMonths(6),
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('discount_rules');
        Schema::dropIfExists('stock_reservations');
    }
};
