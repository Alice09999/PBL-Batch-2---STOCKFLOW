<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AuditLogger
{
    public const GENESIS_HASH = '0000000000000000000000000000000000000000000000000000000000000000';

    public static function record(
        string $eventType,
        string $module,
        ?User $actor = null,
        ?string $entityType = null,
        string|int|null $entityId = null,
        array $payload = [],
        ?Request $request = null,
        ?string $actorEmailOverride = null,
        ?string $actorRoleOverride = null,
    ): AuditLog {
        return DB::transaction(function () use (
            $eventType,
            $module,
            $actor,
            $entityType,
            $entityId,
            $payload,
            $request,
            $actorEmailOverride,
            $actorRoleOverride
        ) {
            // Serialize hash-chain appends to prevent race conditions
            $lastLog = AuditLog::query()
                ->orderByDesc('sequence_no')
                ->lockForUpdate()
                ->first();

            $sequenceNo = $lastLog ? ($lastLog->sequence_no + 1) : 1;
            $prevHash = $lastLog ? $lastLog->record_hash : self::GENESIS_HASH;
            $createdAt = now('UTC')->format('Y-m-d H:i:s.u');
            $entityIdStr = $entityId !== null ? (string) $entityId : null;

            $actorId = $actor?->id;
            $actorEmail = $actor?->email ?? $actorEmailOverride;
            $actorRole = $actor?->role ?? $actorRoleOverride;

            $recordHash = self::computeHash(
                $sequenceNo,
                $prevHash,
                $actorId,
                $actorEmail,
                $actorRole,
                $eventType,
                $module,
                $entityType,
                $entityIdStr,
                $payload,
                $createdAt
            );

            return AuditLog::create([
                'sequence_no' => $sequenceNo,
                'actor_id' => $actorId,
                'actor_email' => $actorEmail,
                'actor_role' => $actorRole,
                'event_type' => $eventType,
                'module' => $module,
                'entity_type' => $entityType,
                'entity_id' => $entityIdStr,
                'ip_address' => $request?->ip(),
                'user_agent' => $request?->userAgent(),
                'payload' => $payload,
                'prev_hash' => $prevHash,
                'record_hash' => $recordHash,
                'created_at' => $createdAt,
            ]);
        });
    }

    public static function computeHash(
        int $sequenceNo,
        string $prevHash,
        ?int $actorId,
        ?string $actorEmail,
        ?string $actorRole,
        string $eventType,
        string $module,
        ?string $entityType,
        ?string $entityId,
        array $payload,
        string $createdAt
    ): string {
        $canonicalPayload = self::sortRecursive($payload);
        $canonical = json_encode([
            'sequence_no' => $sequenceNo,
            'prev_hash' => $prevHash,
            'actor_id' => $actorId,
            'actor_email' => $actorEmail,
            'actor_role' => $actorRole,
            'event_type' => $eventType,
            'module' => $module,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'payload' => $canonicalPayload,
            'created_at' => $createdAt,
        ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

        return hash_hmac('sha256', (string) $canonical, (string) config('app.key'));
    }

    private static function sortRecursive(array $data): array
    {
        if (!array_is_list($data)) {
            ksort($data);
        }
        foreach ($data as $k => $v) {
            if (is_array($v)) {
                $data[$k] = self::sortRecursive($v);
            }
        }

        return $data;
    }

    /**
     * Walks the entire audit_logs chain to verify no tampering or gaps occurred.
     *
     * @return array{valid: bool, checked_count: int, broken_sequence: int|null, reason: string|null}
     */
    public static function verifyChain(): array
    {
        $expectedPrev = self::GENESIS_HASH;
        $expectedSeq = 1;
        $checked = 0;

        $logs = DB::table('audit_logs')
            ->orderBy('sequence_no')
            ->cursor();

        foreach ($logs as $row) {
            $checked++;

            if ((int) $row->sequence_no !== $expectedSeq) {
                return [
                    'valid' => false,
                    'checked_count' => $checked,
                    'broken_sequence' => (int) $row->sequence_no,
                    'reason' => "Sequence gap detected: expected {$expectedSeq}, got {$row->sequence_no}",
                ];
            }

            if ($row->prev_hash !== $expectedPrev) {
                return [
                    'valid' => false,
                    'checked_count' => $checked,
                    'broken_sequence' => (int) $row->sequence_no,
                    'reason' => "Previous hash mismatch at sequence {$row->sequence_no}",
                ];
            }

            $payload = $row->payload ? json_decode($row->payload, true) : [];
            $createdAt = \Carbon\Carbon::parse((string) $row->created_at, 'UTC')->format('Y-m-d H:i:s.u');

            $recomputed = self::computeHash(
                (int) $row->sequence_no,
                (string) $row->prev_hash,
                $row->actor_id !== null ? (int) $row->actor_id : null,
                $row->actor_email,
                $row->actor_role,
                (string) $row->event_type,
                (string) $row->module,
                $row->entity_type,
                $row->entity_id,
                is_array($payload) ? $payload : [],
                $createdAt
            );

            if (!hash_equals($recomputed, (string) $row->record_hash)) {
                return [
                    'valid' => false,
                    'checked_count' => $checked,
                    'broken_sequence' => (int) $row->sequence_no,
                    'reason' => "HMAC signature mismatch at sequence {$row->sequence_no}",
                ];
            }

            $expectedPrev = $row->record_hash;
            $expectedSeq++;
        }

        return [
            'valid' => true,
            'checked_count' => $checked,
            'broken_sequence' => null,
            'reason' => null,
        ];
    }
}
