<?php

namespace App\Console\Commands;

use App\Services\AuditLogger;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class StockflowDailySummaryCommand extends Command
{
    protected $signature = 'stockflow:rekap-harian';

    protected $description = 'Menjalankan stored procedure cursor sp_refresh_daily_summary_cursor() untuk rekap stok harian';

    public function handle(): int
    {
        if (DB::getDriverName() === 'pgsql') {
            DB::statement('CALL sp_refresh_daily_summary_cursor()');
        }

        $count = DB::table('daily_stock_summaries')
            ->where('summary_date', now()->toDateString())
            ->count();

        AuditLogger::record('report.daily_summary.refreshed', 'reports', null, 'DailyStockSummary', null, [
            'rows' => $count,
        ]);

        $this->info("Rekap harian berhasil diperbarui ({$count} gudang).");

        return self::SUCCESS;
    }
}
