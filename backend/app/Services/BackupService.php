<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\File;
use RuntimeException;
use Symfony\Component\Process\Process;

class BackupService
{
    public function backupDir(): string
    {
        $dir = storage_path('app/backups');
        if (!File::exists($dir)) {
            File::makeDirectory($dir, 0755, true);
        }

        return $dir;
    }

    private function pgBinary(string $name): string
    {
        $pgBin = rtrim((string) env('PG_BIN_PATH', 'C:/Program Files/PostgreSQL/17/bin'), '/\\');
        $ext = PHP_OS_FAMILY === 'Windows' ? '.exe' : '';
        $candidate = $pgBin . DIRECTORY_SEPARATOR . $name . $ext;

        return File::exists($candidate) ? $candidate : $name;
    }

    /**
     * @return array<string, string>
     */
    private function pgEnv(string $password): array
    {
        $env = [
            'SystemRoot' => getenv('SystemRoot') ?: 'C:\\Windows',
            'WINDIR' => getenv('WINDIR') ?: 'C:\\Windows',
            'PATH' => getenv('PATH') ?: '',
            'TEMP' => getenv('TEMP') ?: sys_get_temp_dir(),
            'TMP' => getenv('TMP') ?: sys_get_temp_dir(),
        ];

        if ($password !== '') {
            $env['PGPASSWORD'] = $password;
        }

        return $env;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function listBackups(): array
    {
        $dir = $this->backupDir();
        $files = collect(File::files($dir))
            ->filter(fn ($f) => str_ends_with($f->getFilename(), '.sql'))
            ->sortByDesc(fn ($f) => $f->getMTime())
            ->values();

        return $files->map(function ($file) {
            $shaPath = $file->getPathname() . '.sha256';
            $storedHash = File::exists($shaPath) ? trim(File::get($shaPath)) : null;

            return [
                'filename' => $file->getFilename(),
                'size_bytes' => $file->getSize(),
                'created_at' => date('c', $file->getMTime()),
                'sha256' => $storedHash,
            ];
        })->all();
    }

    /**
     * @return array<string, mixed>
     */
    public function createBackup(?User $actor = null, ?Request $request = null): array
    {
        $dir = $this->backupDir();
        $timestamp = now('UTC')->format('Ymd_His');
        $filename = "stockflow_pg_{$timestamp}.sql";
        $filepath = $dir . DIRECTORY_SEPARATOR . $filename;

        $pgDump = $this->pgBinary('pg_dump');
        $host = config('database.connections.pgsql.host', '127.0.0.1');
        $port = (string) config('database.connections.pgsql.port', '5432');
        $db = config('database.connections.pgsql.database', 'stockflow');
        $user = config('database.connections.pgsql.username', 'postgres');
        $password = (string) config('database.connections.pgsql.password', '');

        $process = new Process([
            $pgDump,
            '-h', $host,
            '-p', $port,
            '-U', $user,
            '--clean',
            '--if-exists',
            '--no-owner',
            '--no-privileges',
            '-f', $filepath,
            $db,
        ], null, $this->pgEnv($password));

        $process->setTimeout(120);
        $process->run();

        if (!$process->isSuccessful()) {
            throw new RuntimeException('pg_dump failed: ' . $process->getErrorOutput());
        }

        $sha256 = hash_file('sha256', $filepath);
        File::put($filepath . '.sha256', $sha256);

        $meta = [
            'filename' => $filename,
            'size_bytes' => File::size($filepath),
            'created_at' => now('UTC')->toIso8601String(),
            'sha256' => $sha256,
        ];

        AuditLogger::record(
            'backup.created',
            'backup',
            $actor,
            'Backup',
            $filename,
            $meta,
            $request
        );

        return $meta;
    }

    /**
     * @return array{filename: string, valid: bool, expected_sha256: string|null, actual_sha256: string}
     */
    public function verifyBackup(string $filename): array
    {
        $safe = basename($filename);
        $filepath = $this->backupDir() . DIRECTORY_SEPARATOR . $safe;
        if (!File::exists($filepath) || !str_ends_with($safe, '.sql')) {
            throw new RuntimeException('Backup file not found.');
        }

        $actual = hash_file('sha256', $filepath);
        $shaPath = $filepath . '.sha256';
        $expected = File::exists($shaPath) ? trim(File::get($shaPath)) : null;

        return [
            'filename' => $safe,
            'valid' => $expected !== null && hash_equals($expected, $actual),
            'expected_sha256' => $expected,
            'actual_sha256' => $actual,
        ];
    }

    public function restoreBackup(string $filename, ?User $actor = null, ?Request $request = null): void
    {
        $verification = $this->verifyBackup($filename);
        if (!$verification['valid']) {
            throw new RuntimeException('Backup integrity check failed (SHA-256 mismatch or missing checksum).');
        }

        $filepath = $this->backupDir() . DIRECTORY_SEPARATOR . basename($filename);
        $psql = $this->pgBinary('psql');
        $host = config('database.connections.pgsql.host', '127.0.0.1');
        $port = (string) config('database.connections.pgsql.port', '5432');
        $db = config('database.connections.pgsql.database', 'stockflow');
        $user = config('database.connections.pgsql.username', 'postgres');
        $password = (string) config('database.connections.pgsql.password', '');

        $process = new Process([
            $psql,
            '-h', $host,
            '-p', $port,
            '-U', $user,
            '-d', $db,
            '-v', 'ON_ERROR_STOP=1',
            '-f', $filepath,
        ], null, $this->pgEnv($password));

        $process->setTimeout(180);
        $process->run();

        if (!$process->isSuccessful()) {
            throw new RuntimeException('psql restore failed: ' . $process->getErrorOutput());
        }

        AuditLogger::record(
            'backup.restored',
            'backup',
            $actor,
            'Backup',
            basename($filename),
            ['sha256' => $verification['actual_sha256']],
            $request
        );
    }
}
