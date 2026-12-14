<?php

namespace App\Console\Commands;

use App\Services\BackupService;
use Illuminate\Console\Command;

class StockflowBackupCommand extends Command
{
    protected $signature = 'stockflow:backup';

    protected $description = 'Create a verified PostgreSQL backup snapshot for disaster recovery.';

    public function handle(BackupService $backupService): int
    {
        $meta = $backupService->createBackup();
        $this->info("Backup created: {$meta['filename']} ({$meta['size_bytes']} bytes, sha256: {$meta['sha256']})");

        return self::SUCCESS;
    }
}
