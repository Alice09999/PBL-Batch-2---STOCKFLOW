<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->string('invoice_no', 40)->unique();
            $table->string('direction', 16)->index(); // receivable (AR) | payable (AP)
            $table->string('party_name', 140);
            $table->string('warehouse_id', 32)->index();
            $table->decimal('total_amount', 16, 2);
            $table->decimal('paid_amount', 16, 2)->default(0);
            $table->date('due_date')->index();
            $table->string('status', 24)->default('unpaid')->index(); // unpaid | partial | paid | overdue
            $table->string('payment_method', 40)->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->foreign('warehouse_id')->references('id')->on('warehouses')->restrictOnDelete();
            $table->index(['direction', 'status', 'due_date']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};
