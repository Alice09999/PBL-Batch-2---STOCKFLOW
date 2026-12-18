<?php

namespace App\Jobs;

use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\DB;

class ProcessEmailOutboxJob implements ShouldQueue
{
    use Queueable;

    public function __construct(public readonly int $outboxId)
    {
    }

    public function handle(): void
    {
        DB::table('email_outbox')
            ->where('id', $this->outboxId)
            ->update([
                'status' => 'sent_local_log',
                'sent_at' => now(),
                'updated_at' => now(),
            ]);
    }
}
