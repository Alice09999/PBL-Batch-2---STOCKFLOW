<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('entity_audit_triggers', function (Blueprint $table) {
            $table->id();
            $table->string('table_name', 60);
            $table->string('operation', 16);
            $table->string('record_id', 64)->nullable();
            $table->jsonb('old_data')->nullable();
            $table->jsonb('new_data')->nullable();
            $table->timestamp('changed_at')->useCurrent();
        });

        Schema::create('daily_stock_summaries', function (Blueprint $table) {
            $table->id();
            $table->date('summary_date');
            $table->string('warehouse_id', 32);
            $table->integer('sku_count')->default(0);
            $table->bigInteger('total_units')->default(0);
            $table->decimal('stock_value', 18, 2)->default(0);
            $table->integer('low_stock_count')->default(0);
            $table->timestamp('generated_at')->useCurrent();
            $table->unique(['summary_date', 'warehouse_id']);
        });

        if (DB::getDriverName() !== 'pgsql') {
            return;
        }

        // 1. Function validasi format kode SKU (Fitur 70)
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION fn_validate_sku_code(p_sku TEXT)
            RETURNS BOOLEAN AS $$
            BEGIN
                IF p_sku IS NULL THEN
                    RETURN FALSE;
                END IF;
                RETURN p_sku ~ '^SKU-[0-9]{3,6}$';
            END;
            $$ LANGUAGE plpgsql IMMUTABLE;
        SQL);

        // 2. Stored Procedure dengan parameter OUT terstruktur (Fitur 65)
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE PROCEDURE sp_get_warehouse_kpi_out(
                IN p_warehouse_id TEXT,
                OUT o_sku_count INT,
                OUT o_total_units BIGINT,
                OUT o_stock_value NUMERIC
            )
            LANGUAGE plpgsql AS $$
            BEGIN
                SELECT
                    COUNT(*)::INT,
                    COALESCE(SUM(stock_qty), 0)::BIGINT,
                    COALESCE(SUM(stock_qty * unit_price), 0)::NUMERIC
                INTO o_sku_count, o_total_units, o_stock_value
                FROM products
                WHERE warehouse_id = p_warehouse_id AND deleted_at IS NULL;
            END;
            $$;
        SQL);

        // 3. Stored Procedure batch dengan CURSOR untuk tabel ringkasan harian (Fitur 50, 68, 69)
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE PROCEDURE sp_refresh_daily_summary_cursor()
            LANGUAGE plpgsql AS $$
            DECLARE
                cur_wh CURSOR FOR SELECT id FROM warehouses;
                v_wh_id VARCHAR(32);
                v_sku INT;
                v_units BIGINT;
                v_val NUMERIC;
                v_low INT;
            BEGIN
                OPEN cur_wh;
                LOOP
                    FETCH cur_wh INTO v_wh_id;
                    EXIT WHEN NOT FOUND;

                    SELECT
                        COUNT(*)::INT,
                        COALESCE(SUM(stock_qty), 0)::BIGINT,
                        COALESCE(SUM(stock_qty * unit_price), 0)::NUMERIC,
                        COALESCE(SUM(CASE WHEN stock_qty <= min_stock THEN 1 ELSE 0 END), 0)::INT
                    INTO v_sku, v_units, v_val, v_low
                    FROM products
                    WHERE warehouse_id = v_wh_id AND deleted_at IS NULL;

                    INSERT INTO daily_stock_summaries (
                        summary_date, warehouse_id, sku_count, total_units, stock_value, low_stock_count, generated_at
                    ) VALUES (
                        CURRENT_DATE, v_wh_id, v_sku, v_units, v_val, v_low, NOW()
                    )
                    ON CONFLICT (summary_date, warehouse_id) DO UPDATE SET
                        sku_count = EXCLUDED.sku_count,
                        total_units = EXCLUDED.total_units,
                        stock_value = EXCLUDED.stock_value,
                        low_stock_count = EXCLUDED.low_stock_count,
                        generated_at = NOW();
                END LOOP;
                CLOSE cur_wh;
            END;
            $$;
        SQL);

        // 4. Trigger audit otomatis di level PostgreSQL pada tabel penting (Fitur 55)
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION fn_record_row_audit()
            RETURNS TRIGGER AS $$
            DECLARE
                v_record_id TEXT;
            BEGIN
                IF TG_OP = 'DELETE' THEN
                    v_record_id := OLD.id::TEXT;
                    INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
                    VALUES (TG_TABLE_NAME, TG_OP, v_record_id, to_jsonb(OLD), NULL, NOW());
                    RETURN OLD;
                ELSIF TG_OP = 'UPDATE' THEN
                    v_record_id := NEW.id::TEXT;
                    INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
                    VALUES (TG_TABLE_NAME, TG_OP, v_record_id, to_jsonb(OLD), to_jsonb(NEW), NOW());
                    RETURN NEW;
                ELSE
                    v_record_id := NEW.id::TEXT;
                    INSERT INTO entity_audit_triggers (table_name, operation, record_id, old_data, new_data, changed_at)
                    VALUES (TG_TABLE_NAME, TG_OP, v_record_id, NULL, to_jsonb(NEW), NOW());
                    RETURN NEW;
                END IF;
            END;
            $$ LANGUAGE plpgsql;

            DROP TRIGGER IF EXISTS trg_products_row_audit ON products;
            CREATE TRIGGER trg_products_row_audit
            AFTER INSERT OR UPDATE OR DELETE ON products
            FOR EACH ROW EXECUTE FUNCTION fn_record_row_audit();

            DROP TRIGGER IF EXISTS trg_payments_row_audit ON payments;
            CREATE TRIGGER trg_payments_row_audit
            AFTER INSERT OR UPDATE OR DELETE ON payments
            FOR EACH ROW EXECUTE FUNCTION fn_record_row_audit();

            DROP TRIGGER IF EXISTS trg_approvals_row_audit ON approval_requests;
            CREATE TRIGGER trg_approvals_row_audit
            AFTER INSERT OR UPDATE OR DELETE ON approval_requests
            FOR EACH ROW EXECUTE FUNCTION fn_record_row_audit();
        SQL);

        // 5. Indeks GIN Full-Text Search pada tabel products (Fitur 153)
        DB::unprepared(<<<'SQL'
            CREATE INDEX IF NOT EXISTS idx_products_fts
            ON products USING GIN (
                to_tsvector('simple', coalesce(sku, '') || ' ' || coalesce(name, '') || ' ' || coalesce(category, '') || ' ' || coalesce(supplier_name, ''))
            );
        SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared(<<<'SQL'
                DROP INDEX IF EXISTS idx_products_fts;
                DROP TRIGGER IF EXISTS trg_approvals_row_audit ON approval_requests;
                DROP TRIGGER IF EXISTS trg_payments_row_audit ON payments;
                DROP TRIGGER IF EXISTS trg_products_row_audit ON products;
                DROP FUNCTION IF EXISTS fn_record_row_audit();
                DROP PROCEDURE IF EXISTS sp_refresh_daily_summary_cursor();
                DROP PROCEDURE IF EXISTS sp_get_warehouse_kpi_out(TEXT, INT, BIGINT, NUMERIC);
                DROP FUNCTION IF EXISTS fn_validate_sku_code(TEXT);
            SQL);
        }

        Schema::dropIfExists('daily_stock_summaries');
        Schema::dropIfExists('entity_audit_triggers');
    }
};
