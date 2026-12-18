<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('accounting_periods', function (Blueprint $table) {
            $table->id();
            $table->string('period_ym', 7)->unique(); // YYYY-MM
            $table->boolean('is_closed')->default(false);
            $table->foreignId('closed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('closed_at')->nullable();
            $table->string('notes', 255)->nullable();
            $table->timestamps();
        });

        Schema::create('idempotency_keys', function (Blueprint $table) {
            $table->id();
            $table->string('key', 120);
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('endpoint', 120);
            $table->integer('status_code')->default(201);
            $table->jsonb('response_json');
            $table->timestamp('expires_at');
            $table->timestamps();
            $table->unique(['key', 'user_id', 'endpoint']);
        });

        Schema::create('webhook_logs', function (Blueprint $table) {
            $table->id();
            $table->string('event_type', 80);
            $table->string('target_url', 255);
            $table->jsonb('payload');
            $table->string('signature', 128);
            $table->string('status', 32)->default('dispatched');
            $table->unsignedInteger('attempts')->default(1);
            $table->timestamps();
        });

        Schema::create('user_favorites', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('name', 100);
            $table->string('module', 40)->default('reports');
            $table->jsonb('filters_json');
            $table->timestamps();
        });

        Schema::table('approval_requests', function (Blueprint $table) {
            if (!Schema::hasColumn('approval_requests', 'attachment_path')) {
                $table->string('attachment_path', 255)->nullable()->after('notes');
                $table->string('attachment_name', 160)->nullable()->after('attachment_path');
            }
        });

        Schema::table('users', function (Blueprint $table) {
            if (!Schema::hasColumn('users', 'notification_prefs')) {
                $table->jsonb('notification_prefs')->nullable()->after('two_factor_enabled');
            }
            if (!Schema::hasColumn('users', 'notifications_read_at')) {
                $table->timestamp('notifications_read_at')->nullable()->after('notification_prefs');
            }
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $cols = array_filter(['notification_prefs', 'notifications_read_at'], fn ($c) => Schema::hasColumn('users', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });

        Schema::table('approval_requests', function (Blueprint $table) {
            $cols = array_filter(['attachment_path', 'attachment_name'], fn ($c) => Schema::hasColumn('approval_requests', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });

        Schema::dropIfExists('user_favorites');
        Schema::dropIfExists('webhook_logs');
        Schema::dropIfExists('idempotency_keys');
        Schema::dropIfExists('accounting_periods');
    }
};
