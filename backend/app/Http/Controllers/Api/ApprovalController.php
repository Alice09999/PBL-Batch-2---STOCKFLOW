<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Jobs\DispatchWebhookJob;
use App\Models\ApprovalComment;
use App\Models\ApprovalRequest;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\RbacMatrix;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ApprovalController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 100);
        /** @var User $user */
        $user = $request->user();

        $query = ApprovalRequest::query()
            ->with([
                'warehouse:id,name,city',
                'requester:id,name,email,role,role_label',
                'approver:id,name,email,role,role_label',
            ]);

        // Scope visible document types by role jobdesk
        if ($user->role === 'sales' || $user->role === 'finance') {
            $query->where('type', 'retur');
        } elseif ($user->role === 'purchasing') {
            $query->where('type', 'po');
        } elseif ($user->role === 'admin_gudang') {
            $query->whereIn('type', ['transfer', 'retur']);
        }

        if ($status = $request->query('status')) {
            if ($status !== 'all') {
                $query->where('status', $status);
            }
        }

        if ($type = $request->query('type')) {
            if ($type !== 'all') {
                $query->where('type', $type);
            }
        }

        if ($warehouseId = $request->query('warehouse_id')) {
            if ($warehouseId !== 'all') {
                $query->where('warehouse_id', $warehouseId);
            }
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $like = '%' . strtolower($search) . '%';
            $query->where(function ($q) use ($like) {
                $q->whereRaw('LOWER(code) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(title) LIKE ?', [$like])
                    ->orWhereRaw('LOWER(partner_name) LIKE ?', [$like]);
            });
        }

        return response()->json(
            $query->orderByDesc('id')->paginate($perPage)
        );
    }

    public function store(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $currentPeriod = now()->format('Y-m');
        $isClosed = DB::table('accounting_periods')
            ->where('period_ym', $currentPeriod)
            ->where('is_closed', true)
            ->exists();

        if ($isClosed) {
            return response()->json([
                'message' => "Periode akuntansi {$currentPeriod} sudah ditutup. Pengajuan baru diblokir.",
            ], 422);
        }

        $idempotencyKey = trim((string) $request->header('Idempotency-Key', ''));
        if ($idempotencyKey !== '') {
            $existing = DB::table('idempotency_keys')
                ->where('key', $idempotencyKey)
                ->where('user_id', $user->id)
                ->where('endpoint', 'approvals.store')
                ->where('expires_at', '>', now())
                ->first();

            if ($existing) {
                $cachedPayload = json_decode((string) $existing->response_json, true) ?? [];
                $cachedPayload['idempotent_replay'] = true;

                return response()->json($cachedPayload, (int) $existing->status_code);
            }
        }

        $validated = $request->validate([
            'type' => ['required', 'in:po,transfer,retur'],
            'title' => ['required', 'string', 'max:200'],
            'partner_name' => ['required', 'string', 'max:140'],
            'warehouse_id' => ['required', 'exists:warehouses,id'],
            'amount' => ['required', 'numeric', 'min:0'],
            'units' => ['required', 'integer', 'min:1'],
            'notes' => ['nullable', 'string', 'max:1000'],
            'submit_now' => ['sometimes', 'boolean'],
            'attachment' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ]);

        $attachmentPath = null;
        $attachmentName = null;
        if ($request->hasFile('attachment')) {
            $file = $request->file('attachment');
            $attachmentPath = $file->store('attachments', 'local');
            $attachmentName = Str::limit(preg_replace('/[^A-Za-z0-9._-]/', '_', $file->getClientOriginalName()), 150, '');
        }

        $submitNow = (bool) ($validated['submit_now'] ?? true);
        $prefix = strtoupper($validated['type']);
        $code = sprintf('%s-%s-%s', $prefix, now()->format('Ym'), strtoupper(Str::random(5)));

        $approval = ApprovalRequest::create([
            'code' => $code,
            'type' => $validated['type'],
            'title' => $validated['title'],
            'partner_name' => $validated['partner_name'],
            'warehouse_id' => $validated['warehouse_id'],
            'amount' => $validated['amount'],
            'units' => $validated['units'],
            'notes' => $validated['notes'] ?? null,
            'attachment_path' => $attachmentPath,
            'attachment_name' => $attachmentName,
            'status' => $submitNow ? ApprovalRequest::STATUS_PENDING : ApprovalRequest::STATUS_DRAFT,
            'requested_by' => $user->id,
            'submitted_at' => $submitNow ? now() : null,
        ]);

        Cache::flush();

        AuditLogger::record(
            $submitNow ? 'approval.submitted' : 'approval.created',
            $this->moduleForType($approval->type),
            $user,
            'ApprovalRequest',
            $approval->id,
            $approval->only(['code', 'type', 'title', 'amount', 'units', 'status']),
            $request
        );

        $responseBody = $approval->load(['warehouse', 'requester', 'approver'])->toArray();

        if ($idempotencyKey !== '') {
            DB::table('idempotency_keys')->insertOrIgnore([
                'key' => $idempotencyKey,
                'user_id' => $user->id,
                'endpoint' => 'approvals.store',
                'status_code' => 201,
                'response_json' => json_encode($responseBody),
                'expires_at' => now()->addHours(24),
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        return response()->json($responseBody, 201);
    }

    public function submit(Request $request, ApprovalRequest $approval): JsonResponse
    {
        if ($approval->status !== ApprovalRequest::STATUS_DRAFT) {
            return response()->json(['message' => 'Hanya pengajuan berstatus draft yang dapat diajukan.'], 422);
        }

        $approval->update([
            'status' => ApprovalRequest::STATUS_PENDING,
            'submitted_at' => now(),
        ]);

        Cache::flush();

        AuditLogger::record(
            'approval.submitted',
            $this->moduleForType($approval->type),
            $request->user(),
            'ApprovalRequest',
            $approval->id,
            ['code' => $approval->code],
            $request
        );

        return response()->json($approval->load(['warehouse', 'requester', 'approver']));
    }

    public function approve(Request $request, ApprovalRequest $approval): JsonResponse
    {
        return $this->review($request, $approval, true);
    }

    public function reject(Request $request, ApprovalRequest $approval): JsonResponse
    {
        return $this->review($request, $approval, false);
    }

    private function review(Request $request, ApprovalRequest $approval, bool $isApprove): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        if (!RbacMatrix::canApprove($user->role, $approval->type)) {
            return response()->json([
                'message' => "Peran '{$user->role}' tidak memiliki wewenang persetujuan untuk tipe '{$approval->type}'.",
            ], 403);
        }

        if ($approval->status !== ApprovalRequest::STATUS_PENDING) {
            return response()->json([
                'message' => 'Dokumen tidak dalam status menunggu persetujuan.',
            ], 422);
        }

        // Strict Maker-Checker enforcement: creator cannot approve/reject their own request
        if ((int) $approval->requested_by === (int) $user->id) {
            AuditLogger::record(
                'approval.self_review_blocked',
                $this->moduleForType($approval->type),
                $user,
                'ApprovalRequest',
                $approval->id,
                ['code' => $approval->code],
                $request
            );

            return response()->json([
                'message' => 'Pelanggaran pemisahan tugas (Maker-Checker): pembuat pengajuan tidak boleh menyetujui/menolak pengajuannya sendiri.',
            ], 422);
        }

        $validated = $request->validate([
            'review_note' => [$isApprove ? 'nullable' : 'required', 'string', 'max:500'],
        ]);

        $approval->update([
            'status' => $isApprove ? ApprovalRequest::STATUS_APPROVED : ApprovalRequest::STATUS_REJECTED,
            'approved_by' => $user->id,
            'reviewed_at' => now(),
            'review_note' => $validated['review_note'] ?? null,
        ]);

        Cache::flush();

        AuditLogger::record(
            $isApprove ? 'approval.approved' : 'approval.rejected',
            $this->moduleForType($approval->type),
            $user,
            'ApprovalRequest',
            $approval->id,
            [
                'code' => $approval->code,
                'status' => $approval->status,
                'review_note' => $approval->review_note,
            ],
            $request
        );

        DispatchWebhookJob::dispatch(
            $isApprove ? 'approval.approved' : 'approval.rejected',
            [
                'code' => $approval->code,
                'type' => $approval->type,
                'status' => $approval->status,
                'amount' => $approval->amount,
                'reviewed_by' => $user->email,
            ]
        );

        return response()->json($approval->load(['warehouse', 'requester', 'approver']));
    }

    public function uploadAttachment(Request $request, ApprovalRequest $approval): JsonResponse
    {
        $request->validate([
            'attachment' => ['required', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:2048'],
        ]);

        $file = $request->file('attachment');
        $path = $file->store('attachments', 'local');
        $safeName = Str::limit(preg_replace('/[^A-Za-z0-9._-]/', '_', $file->getClientOriginalName()), 150, '');

        $approval->update([
            'attachment_path' => $path,
            'attachment_name' => $safeName,
        ]);

        AuditLogger::record(
            'approval.attachment_uploaded',
            $this->moduleForType($approval->type),
            $request->user(),
            'ApprovalRequest',
            $approval->id,
            ['code' => $approval->code, 'attachment_name' => $safeName],
            $request
        );

        return response()->json([
            'attachment_name' => $safeName,
            'message' => 'Lampiran dokumen berhasil diunggah.',
        ]);
    }

    public function downloadAttachment(ApprovalRequest $approval)
    {
        if (!$approval->attachment_path || !Storage::disk('local')->exists($approval->attachment_path)) {
            return response()->json(['message' => 'Lampiran tidak ditemukan.'], 404);
        }

        return Storage::disk('local')->download($approval->attachment_path, $approval->attachment_name ?: 'lampiran.pdf');
    }

    public function comments(ApprovalRequest $approval): JsonResponse
    {
        $items = ApprovalComment::query()
            ->where('approval_request_id', $approval->id)
            ->with('user:id,name,role_label')
            ->orderBy('id')
            ->get();

        return response()->json(['comments' => $items]);
    }

    public function addComment(Request $request, ApprovalRequest $approval): JsonResponse
    {
        $validated = $request->validate([
            'comment' => ['required', 'string', 'min:2', 'max:500'],
        ]);

        $comment = ApprovalComment::create([
            'approval_request_id' => $approval->id,
            'user_id' => $request->user()->id,
            'comment' => trim($validated['comment']),
        ]);

        AuditLogger::record(
            'approval.commented',
            $this->moduleForType($approval->type),
            $request->user(),
            'ApprovalRequest',
            $approval->id,
            ['code' => $approval->code],
            $request
        );

        return response()->json($comment->load('user:id,name,role_label'), 201);
    }

    private function moduleForType(string $type): string
    {
        return match ($type) {
            'po' => 'pembelian',
            'transfer' => 'transfer_gudang',
            'retur' => 'retur',
            default => 'pembelian',
        };
    }
}
