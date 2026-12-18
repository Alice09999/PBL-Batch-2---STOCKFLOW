<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // 1. Login: External identities (82, 85), Trusted devices (88), Magic links (87)
        Schema::create('external_identities', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('provider', 32); // google_sim, github_sim, sso_local
            $table->string('provider_user_id', 120);
            $table->string('provider_email', 160);
            $table->timestamps();
            $table->unique(['provider', 'provider_user_id']);
        });

        Schema::create('trusted_devices', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('device_name', 120);
            $table->string('ip_address', 45)->nullable();
            $table->timestamp('last_seen_at')->useCurrent();
            $table->timestamp('revoked_at')->nullable();
            $table->timestamps();
        });

        Schema::create('magic_link_tokens', function (Blueprint $table) {
            $table->id();
            $table->string('email', 160)->index();
            $table->string('token_hash', 64)->unique();
            $table->timestamp('expires_at');
            $table->timestamp('used_at')->nullable();
            $table->timestamps();
        });

        // 2. Hak Akses: Temporary permissions (21), Role change approvals (22), Access reviews (91)
        Schema::create('temporary_permissions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('module', 40);
            $table->string('access_level', 16); // view | full
            $table->timestamp('expires_at');
            $table->foreignId('granted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::create('permission_change_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('requested_role', 40);
            $table->string('reason', 255);
            $table->string('status', 24)->default('pending'); // pending | approved | rejected
            $table->foreignId('requested_by')->constrained('users')->cascadeOnDelete();
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();
        });

        Schema::create('access_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reviewer_id')->constrained('users')->cascadeOnDelete();
            $table->integer('total_users_reviewed')->default(0);
            $table->string('notes', 255)->nullable();
            $table->timestamp('reviewed_at')->useCurrent();
            $table->timestamps();
        });

        // 3. Data Induk: Reference tables (29), Product versions (32), Warehouse hierarchy (94)
        Schema::create('reference_categories', function (Blueprint $table) {
            $table->id();
            $table->string('code', 32)->unique();
            $table->string('name', 80)->unique();
            $table->timestamps();
        });

        Schema::create('reference_units', function (Blueprint $table) {
            $table->id();
            $table->string('code', 24)->unique();
            $table->string('name', 40)->unique();
            $table->timestamps();
        });

        Schema::create('product_versions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->unsignedInteger('version_no');
            $table->jsonb('snapshot_json');
            $table->foreignId('changed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::table('warehouses', function (Blueprint $table) {
            if (!Schema::hasColumn('warehouses', 'parent_warehouse_id')) {
                $table->string('parent_warehouse_id', 32)->nullable()->after('capacity_units');
            }
        });

        // 4. Audit, Kinerja & API: Error logs (57, 167), Audit archive (61), Slow query logs (74), Email outbox (133)
        Schema::create('error_logs', function (Blueprint $table) {
            $table->id();
            $table->string('level', 20)->default('error');
            $table->string('context', 120)->nullable();
            $table->text('message');
            $table->jsonb('meta')->nullable();
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('audit_logs_archive', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('original_sequence_no');
            $table->string('event_type', 100);
            $table->string('module', 60);
            $table->string('actor_email', 160)->nullable();
            $table->jsonb('payload')->nullable();
            $table->string('record_hash', 64);
            $table->timestamp('archived_at')->useCurrent();
        });

        Schema::create('slow_query_logs', function (Blueprint $table) {
            $table->id();
            $table->text('sql_text');
            $table->decimal('duration_ms', 10, 2);
            $table->timestamp('recorded_at')->useCurrent();
        });

        Schema::create('email_outbox', function (Blueprint $table) {
            $table->id();
            $table->string('recipient', 160);
            $table->string('subject', 200);
            $table->text('body');
            $table->string('status', 24)->default('queued');
            $table->timestamp('sent_at')->nullable();
            $table->timestamps();
        });

        Schema::table('users', function (Blueprint $table) {
            if (!Schema::hasColumn('users', 'encrypted_identity_note')) {
                $table->text('encrypted_identity_note')->nullable()->after('notifications_read_at');
            }
        });

        // Seed reference categories & units
        $now = now();
        DB::table('reference_categories')->insertOrIgnore([
            ['code' => 'SEMBAKO', 'name' => 'Sembako & Bahan Pokok', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'MINUMAN', 'name' => 'Minuman Kemasan', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'SNACK', 'name' => 'Makanan Ringan', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'ATK', 'name' => 'Perlengkapan & Kebersihan', 'created_at' => $now, 'updated_at' => $now],
        ]);
        DB::table('reference_units')->insertOrIgnore([
            ['code' => 'KTN', 'name' => 'Karton', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'SAK', 'name' => 'Sak', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'PCS', 'name' => 'Pcs', 'created_at' => $now, 'updated_at' => $now],
            ['code' => 'BOX', 'name' => 'Box', 'created_at' => $now, 'updated_at' => $now],
        ]);

        if (DB::getDriverName() === 'pgsql') {
            // 5. Partitioned table in PostgreSQL (114) & Read-only DB role (19)
            DB::unprepared(<<<'SQL'
                CREATE TABLE IF NOT EXISTS activity_metrics_partitioned (
                    id BIGSERIAL,
                    metric_date DATE NOT NULL,
                    module VARCHAR(40) NOT NULL,
                    hit_count INT NOT NULL DEFAULT 1,
                    PRIMARY KEY (id, metric_date)
                ) PARTITION BY RANGE (metric_date);

                CREATE TABLE IF NOT EXISTS activity_metrics_2026_12
                PARTITION OF activity_metrics_partitioned
                FOR VALUES FROM ('2026-12-01') TO ('2027-01-01');

                CREATE TABLE IF NOT EXISTS activity_metrics_2027_01
                PARTITION OF activity_metrics_partitioned
                FOR VALUES FROM ('2027-01-01') TO ('2027-02-01');

                DO $$
                BEGIN
                    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'stockflow_readonly') THEN
                        CREATE ROLE stockflow_readonly NOLOGIN;
                    END IF;
                    GRANT SELECT ON ALL TABLES IN SCHEMA public TO stockflow_readonly;
                EXCEPTION WHEN insufficient_privilege THEN
                    NULL;
                END $$;
            SQL);
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::unprepared('DROP TABLE IF EXISTS activity_metrics_partitioned CASCADE;');
        }

        Schema::table('users', function (Blueprint $table) {
            if (Schema::hasColumn('users', 'encrypted_identity_note')) {
                $table->dropColumn('encrypted_identity_note');
            }
        });
        Schema::table('warehouses', function (Blueprint $table) {
            if (Schema::hasColumn('warehouses', 'parent_warehouse_id')) {
                $table->dropColumn('parent_warehouse_id');
            }
        });

        Schema::dropIfExists('email_outbox');
        Schema::dropIfExists('slow_query_logs');
        Schema::dropIfExists('audit_logs_archive');
        Schema::dropIfExists('error_logs');
        Schema::dropIfExists('product_versions');
        Schema::dropIfExists('reference_units');
        Schema::dropIfExists('reference_categories');
        Schema::dropIfExists('access_reviews');
        Schema::dropIfExists('permission_change_requests');
        Schema::dropIfExists('temporary_permissions');
        Schema::dropIfExists('magic_link_tokens');
        Schema::dropIfExists('trusted_devices');
        Schema::dropIfExists('external_identities');
    }
};
