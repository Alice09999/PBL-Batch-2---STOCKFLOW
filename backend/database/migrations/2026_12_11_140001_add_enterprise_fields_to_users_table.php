<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('role', 32)->default('sales')->index();
            $table->string('role_label', 64)->default('Sales');
            $table->string('department', 100)->default('Operasional');
            $table->string('initials', 8)->default('US');
            $table->boolean('is_active')->default(true)->index();
            $table->unsignedSmallInteger('failed_login_attempts')->default(0);
            $table->timestamp('locked_until')->nullable();
            $table->timestamp('last_login_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn([
                'role',
                'role_label',
                'department',
                'initials',
                'is_active',
                'failed_login_attempts',
                'locked_until',
                'last_login_at',
            ]);
        });
    }
};
