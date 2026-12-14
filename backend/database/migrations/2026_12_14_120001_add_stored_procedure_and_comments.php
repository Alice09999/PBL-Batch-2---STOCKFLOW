<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('approval_comments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('approval_request_id')->constrained('approval_requests')->cascadeOnDelete();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->text('comment');
            $table->timestamps();

            $table->index(['approval_request_id', 'created_at']);
        });

        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared(<<<'SQL'
                CREATE OR REPLACE PROCEDURE sp_mark_overdue_invoices()
                LANGUAGE plpgsql
                AS $$
                BEGIN
                    UPDATE payments
                    SET status = 'overdue', updated_at = NOW()
                    WHERE deleted_at IS NULL
                      AND status IN ('unpaid', 'partial')
                      AND due_date < CURRENT_DATE;
                END;
                $$;
            SQL);
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared('DROP PROCEDURE IF EXISTS sp_mark_overdue_invoices();');
        }

        Schema::dropIfExists('approval_comments');
    }
};
