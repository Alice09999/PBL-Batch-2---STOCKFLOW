<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class StockflowBenchmarkSeedCommand extends Command
{
    protected $signature = 'stockflow:seed-benchmark {--rows=10000 : Jumlah baris data uji yang dibangkitkan}';

    protected $description = 'Membangkitkan data uji puluhan ribu baris pada entity_audit_triggers untuk uji indeks & EXPLAIN ANALYZE';

    public function handle(): int
    {
        $rows = max(100, (int) $this->option('rows'));
        $now = now();
        $batch = [];
        $inserted = 0;

        for ($i = 1; $i <= $rows; $i++) {
            $batch[] = [
                'table_name' => 'benchmark_sample',
                'operation' => $i % 2 === 0 ? 'UPDATE' : 'INSERT',
                'record_id' => (string) $i,
                'old_data' => json_encode(['seq' => $i, 'qty' => $i % 100]),
                'new_data' => json_encode(['seq' => $i, 'qty' => ($i % 100) + 5]),
                'changed_at' => $now,
            ];

            if (count($batch) === 1000) {
                DB::table('entity_audit_triggers')->insert($batch);
                $inserted += count($batch);
                $batch = [];
            }
        }

        if ($batch !== []) {
            DB::table('entity_audit_triggers')->insert($batch);
            $inserted += count($batch);
        }

        $this->info("Berhasil membangkitkan {$inserted} baris data uji pada entity_audit_triggers.");

        return self::SUCCESS;
    }
}
