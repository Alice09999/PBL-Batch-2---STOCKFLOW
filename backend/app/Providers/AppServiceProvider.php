<?php

namespace App\Providers;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        DB::listen(function ($query) {
            if ($query->time > 150 && !str_contains($query->sql, 'slow_query_logs')) {
                try {
                    DB::table('slow_query_logs')->insert([
                        'sql_text' => substr($query->sql, 0, 1000),
                        'duration_ms' => $query->time,
                        'recorded_at' => now(),
                    ]);
                } catch (\Throwable) {
                    // ignore during migrations
                }
            }
        });
    }
}
