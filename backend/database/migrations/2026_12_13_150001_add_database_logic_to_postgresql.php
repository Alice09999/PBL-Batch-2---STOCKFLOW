<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }

        // 1. CHECK constraints at PostgreSQL level
        DB::unprepared(<<<'SQL'
            ALTER TABLE products
                ADD CONSTRAINT chk_products_stock_nonneg CHECK (stock_qty >= 0),
                ADD CONSTRAINT chk_products_min_nonneg CHECK (min_stock >= 0),
                ADD CONSTRAINT chk_products_price_nonneg CHECK (unit_price >= 0);

            ALTER TABLE payments
                ADD CONSTRAINT chk_payments_total_pos CHECK (total_amount > 0),
                ADD CONSTRAINT chk_payments_paid_range CHECK (paid_amount >= 0 AND paid_amount <= total_amount);

            ALTER TABLE approval_requests
                ADD CONSTRAINT chk_approvals_amount_nonneg CHECK (amount >= 0),
                ADD CONSTRAINT chk_approvals_units_pos CHECK (units >= 1);
        SQL);

        // 2. PostgreSQL Stored Function for stock health classification
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION fn_stock_health_status(p_stock INT, p_min INT)
            RETURNS TEXT AS $$
            BEGIN
                IF p_stock <= GREATEST(5, p_min / 2) THEN
                    RETURN 'Kritis';
                ELSIF p_stock <= p_min THEN
                    RETURN 'Menipis';
                ELSE
                    RETURN 'Aman';
                END IF;
            END;
            $$ LANGUAGE plpgsql IMMUTABLE;
        SQL);

        // 3. PostgreSQL Trigger to auto-sync payment status when paid_amount changes
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION fn_sync_payment_status()
            RETURNS TRIGGER AS $$
            BEGIN
                IF NEW.paid_amount >= NEW.total_amount THEN
                    NEW.status := 'paid';
                    IF NEW.paid_at IS NULL THEN
                        NEW.paid_at := NOW();
                    END IF;
                ELSIF NEW.paid_amount > 0 AND NEW.status = 'unpaid' THEN
                    NEW.status := 'partial';
                END IF;
                RETURN NEW;
            END;
            $$ LANGUAGE plpgsql;

            CREATE TRIGGER trg_payments_auto_status
            BEFORE INSERT OR UPDATE ON payments
            FOR EACH ROW
            EXECUTE FUNCTION fn_sync_payment_status();
        SQL);

        // 4. PostgreSQL Views for reporting & analytics
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE VIEW v_warehouse_stock_summary AS
            SELECT
                w.id AS warehouse_id,
                w.name AS warehouse_name,
                w.city,
                w.capacity_units,
                COUNT(p.id) AS sku_count,
                COALESCE(SUM(p.stock_qty), 0) AS total_units,
                COALESCE(SUM(p.stock_qty * p.unit_price), 0) AS stock_value,
                SUM(CASE WHEN p.stock_qty <= p.min_stock THEN 1 ELSE 0 END) AS low_stock_count
            FROM warehouses w
            LEFT JOIN products p ON p.warehouse_id = w.id AND p.deleted_at IS NULL
            GROUP BY w.id, w.name, w.city, w.capacity_units;

            CREATE OR REPLACE VIEW v_outstanding_payments AS
            SELECT
                id,
                invoice_no,
                direction,
                party_name,
                warehouse_id,
                total_amount,
                paid_amount,
                (total_amount - paid_amount) AS remaining_amount,
                due_date,
                status
            FROM payments
            WHERE deleted_at IS NULL AND status <> 'paid';
        SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }

        DB::unprepared(<<<'SQL'
            DROP VIEW IF EXISTS v_outstanding_payments;
            DROP VIEW IF EXISTS v_warehouse_stock_summary;
            DROP TRIGGER IF EXISTS trg_payments_auto_status ON payments;
            DROP FUNCTION IF EXISTS fn_sync_payment_status();
            DROP FUNCTION IF EXISTS fn_stock_health_status(INT, INT);
            ALTER TABLE approval_requests
                DROP CONSTRAINT IF EXISTS chk_approvals_amount_nonneg,
                DROP CONSTRAINT IF EXISTS chk_approvals_units_pos;
            ALTER TABLE payments
                DROP CONSTRAINT IF EXISTS chk_payments_total_pos,
                DROP CONSTRAINT IF EXISTS chk_payments_paid_range;
            ALTER TABLE products
                DROP CONSTRAINT IF EXISTS chk_products_stock_nonneg,
                DROP CONSTRAINT IF EXISTS chk_products_min_nonneg,
                DROP CONSTRAINT IF EXISTS chk_products_price_nonneg;
        SQL);
    }
};
