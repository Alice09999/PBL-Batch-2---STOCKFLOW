<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use LogicException;

class AuditLog extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'sequence_no',
        'actor_id',
        'actor_email',
        'actor_role',
        'event_type',
        'module',
        'entity_type',
        'entity_id',
        'ip_address',
        'user_agent',
        'payload',
        'prev_hash',
        'record_hash',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'sequence_no' => 'integer',
            'payload' => 'array',
            'created_at' => 'datetime:Y-m-d\TH:i:s.uP',
        ];
    }

    protected static function booted(): void
    {
        static::updating(function () {
            throw new LogicException('AuditLog records are immutable and cannot be updated.');
        });

        static::deleting(function () {
            throw new LogicException('AuditLog records are immutable and cannot be deleted.');
        });
    }

    public function actor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_id');
    }
}
