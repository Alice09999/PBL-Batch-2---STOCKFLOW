<?php

namespace App\Console\Commands;

use App\Services\AuditLogger;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class ArchiveAuditLogsCommand extends Command
{
    protected $signature = 'stockflow:archive-logs {--days=90 : Arsipkan salinan log lebih lama dari N hari}';

    protected $description = 'Menyalin log audit lama ke tabel audit_logs_archive sesuai kebijakan retensi';

    public function handle(): int
    {
        $days = max(0, (int) $this->option('days'));
        $cutoff = now()->subDays($days);

        $rows = DB::table('audit_logs')
            ->where('created_at', '<=', $cutoff)
            ->orderBy('sequence_no')
            ->limit(500)
            ->get();

        $archived = 0;
        foreach ($rows as $row) {
            $exists = DB::table('audit_logs_archive')
                ->where('original_sequence_no', $row->sequence_no)
                ->exists();
            if ($exists) {
                continue;
            }
            DB::table('audit_logs_archive')->insert([
                'original_sequence_no' => $row->sequence_no,
                'event_type' => $row->event_type,
                'module' => $row->module,
                'actor_email' => $row->actor_email,
                'payload' => $row->payload,
                'record_hash' => $row->record_hash,
                'archived_at' => now(),
            ]);
            $archived++;
        }

        AuditLogger::record('audit.archived', 'audit', null, 'AuditLogArchive', null, [
            'archived_count' => $archived,
            'days' => $days,
        ]);

        $this->info("Berhasil mengarsipkan {$archived} catatan log ke audit_logs_archive.");

        return self::SUCCESS;
    }
}
