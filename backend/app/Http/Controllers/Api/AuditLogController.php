<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Services\AuditLogger;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AuditLogController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 20), 1), 100);
        $query = AuditLog::query();

        if ($module = $request->query('module')) {
            if ($module !== 'all') {
                $query->where('module', $module);
            }
        }

        if ($eventType = $request->query('event_type')) {
            if ($eventType !== 'all') {
                $query->where('event_type', $eventType);
            }
        }

        if ($actorRole = $request->query('actor_role')) {
            if ($actorRole !== 'all') {
                $query->where('actor_role', $actorRole);
            }
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $like = '%' . strtolower($search) . '%';
            $query->where(function ($q) use ($like) {
                $q->whereRaw('LOWER(event_type) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(COALESCE(actor_email, \'\')) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(COALESCE(entity_id, \'\')) LIKE ?', [$like]);
            });
        }

        return response()->json(
            $query->orderByDesc('sequence_no')->paginate($perPage)
        );
    }

    public function verify(): JsonResponse
    {
        return response()->json(AuditLogger::verifyChain());
    }
}
