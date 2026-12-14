<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('audit_logs', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('sequence_no')->unique();
            $table->foreignId('actor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('actor_email', 160)->nullable()->index();
            $table->string('actor_role', 32)->nullable()->index();
            $table->string('event_type', 80)->index();
            $table->string('module', 40)->index();
            $table->string('entity_type', 80)->nullable();
            $table->string('entity_id', 64)->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->jsonb('payload')->nullable();
            $table->char('prev_hash', 64);
            $table->char('record_hash', 64)->unique();
            $table->timestamp('created_at', 6);

            $table->index(['module', 'created_at']);
            $table->index(['event_type', 'created_at']);
            $table->index(['entity_type', 'entity_id']);
        });

        // PostgreSQL-level immutability: block UPDATE and DELETE on audit_logs
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared(<<<'SQL'
                CREATE OR REPLACE FUNCTION prevent_audit_log_mutation()
                RETURNS TRIGGER AS $$
                BEGIN
                    RAISE EXCEPTION 'audit_logs is immutable: % operations are forbidden', TG_OP;
                END;
                $$ LANGUAGE plpgsql;

                CREATE TRIGGER trg_audit_logs_immutable
                BEFORE UPDATE OR DELETE ON audit_logs
                FOR EACH ROW
                EXECUTE FUNCTION prevent_audit_log_mutation();
            SQL);
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared('DROP TRIGGER IF EXISTS trg_audit_logs_immutable ON audit_logs;');
            DB::unprepared('DROP FUNCTION IF EXISTS prevent_audit_log_mutation();');
        }

        Schema::dropIfExists('audit_logs');
    }
};
