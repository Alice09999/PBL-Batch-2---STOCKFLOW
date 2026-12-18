<?php

namespace App\Console\Commands;

use App\Services\AuditLogger;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class RotateKeysCommand extends Command
{
    protected $signature = 'stockflow:rotate-keys {--days=30 : Cabut personal access token yang lebih lama dari N hari}';

    protected $description = 'Rotasi token kedaluwarsa & pembersihan kunci lama untuk keamanan berkala';

    public function handle(): int
    {
        $days = max(1, (int) $this->option('days'));
        $revoked = DB::table('personal_access_tokens')
            ->where(function ($q) use ($days) {
                $q->whereNotNull('expires_at')->where('expires_at', '<', now())
                    ->orWhere('created_at', '<', now()->subDays($days));
            })
            ->delete();

        AuditLogger::record('security.keys_rotated', 'keamanan', null, 'PersonalAccessToken', null, [
            'revoked_tokens' => $revoked,
            'days' => $days,
        ]);

        $this->info("Rotasi kunci selesai ({$revoked} token kedaluwarsa/lama dicabut).");

        return self::SUCCESS;
    }
}
