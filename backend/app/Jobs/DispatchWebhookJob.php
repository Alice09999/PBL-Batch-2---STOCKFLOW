<?php

namespace App\Jobs;

use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\DB;

class DispatchWebhookJob implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    /**
     * @param array<string, mixed> $payload
     */
    public function __construct(
        public readonly string $eventType,
        public readonly array $payload,
        public readonly string $targetUrl = 'https://webhook.stockflow.local/events'
    ) {
    }

    public function handle(): void
    {
        $encoded = json_encode($this->payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) ?: '{}';
        $secret = (string) config('app.key', 'stockflow-webhook-secret');
        $signature = hash_hmac('sha256', $encoded, $secret);

        DB::table('webhook_logs')->insert([
            'event_type' => $this->eventType,
            'target_url' => $this->targetUrl,
            'payload' => $encoded,
            'signature' => $signature,
            'status' => 'delivered_local',
            'attempts' => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
