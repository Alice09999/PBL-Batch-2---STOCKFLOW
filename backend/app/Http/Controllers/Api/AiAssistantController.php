<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ApprovalRequest;
use App\Models\Product;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\RbacMatrix;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Symfony\Component\Process\Process;

class AiAssistantController extends Controller
{
    public function ask(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'question' => ['required', 'string', 'min:3', 'max:600'],
        ]);

        /** @var User $user */
        $user = $request->user();
        $question = $this->maskPii(trim($validated['question']));
        $context = $this->buildRoleScopedContext($user);

        $apiKey = (string) env('GEMINI_API_KEY', '');
        $usedGemini = false;
        $answer = '';

        if ($apiKey !== '' && $apiKey !== 'MY_GEMINI_API_KEY') {
            $answer = $this->queryGemini($apiKey, $user, $question, $context);
            $usedGemini = $answer !== '';
        }

        if ($answer === '') {
            $answer = $this->buildGroundedFallback($user, $question, $context);
        }

        AuditLogger::record(
            'ai.query',
            'ai',
            $user,
            'AiAssistant',
            $user->role,
            [
                'engine' => $usedGemini ? 'gemini-3.5-flash-lite' : 'postgresql-grounded',
                'question_preview' => mb_substr($question, 0, 120),
                'context_keys' => array_keys($context),
            ],
            $request
        );

        return response()->json([
            'answer' => $answer,
            'engine' => $usedGemini ? 'Gemini 3.5 Flash-Lite + PostgreSQL' : 'PostgreSQL Grounded Assistant',
            'role_scope' => $user->role_label,
        ]);
    }

    private function maskPii(string $text): string
    {
        // Mask email addresses & long numeric IDs before sending to external LLM
        $masked = preg_replace('/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/', '[EMAIL_DISAMARKAN]', $text);

        return (string) preg_replace('/\b\d{10,16}\b/', '[NOMOR_DISAMARKAN]', (string) $masked);
    }

    /**
     * Strict read-only, RBAC-filtered PostgreSQL context.
     *
     * @return array<string, mixed>
     */
    private function buildRoleScopedContext(User $user): array
    {
        $permissions = [];
        foreach (array_keys(RbacMatrix::MATRIX) as $module) {
            $level = RbacMatrix::accessLevel($user->role, $module);
            if ($level !== RbacMatrix::LEVEL_NONE) {
                $permissions[$module] = $level;
            }
        }

        $ctx = [
            'role' => $user->role_label,
            'role_code' => $user->role,
            'allowed_modules' => $permissions,
            'approval_authority' => [
                'can_approve_po' => RbacMatrix::canApprove($user->role, 'po'),
                'can_approve_transfer' => RbacMatrix::canApprove($user->role, 'transfer'),
                'can_approve_retur' => RbacMatrix::canApprove($user->role, 'retur'),
            ],
            'generated_at_utc' => now('UTC')->toIso8601String(),
        ];

        // Warehouse & SKU metrics (allowed for super_admin, owner, admin_gudang, purchasing, sales)
        if (in_array($user->role, ['super_admin', 'owner', 'admin_gudang', 'purchasing', 'sales'], true)) {
            $ctx['total_active_sku'] = Product::count();
            $ctx['total_stock_units'] = (int) Product::sum('stock_qty');
            $ctx['low_stock_skus'] = Product::query()
                ->whereColumn('stock_qty', '<=', 'min_stock')
                ->orderBy('stock_qty')
                ->limit(6)
                ->get(['sku', 'name', 'warehouse_id', 'stock_qty', 'min_stock', 'unit'])
                ->toArray();
        }

        // Warehouse capacity summary (super_admin, owner, admin_gudang)
        if (in_array($user->role, ['super_admin', 'owner', 'admin_gudang'], true) && DB::getDriverName() === 'pgsql') {
            $ctx['warehouses'] = DB::table('v_warehouse_stock_summary')
                ->get(['warehouse_name', 'city', 'sku_count', 'total_units', 'low_stock_count'])
                ->toArray();
        }

        // Approval queues scoped by role
        $approvalCounts = ApprovalRequest::query()
            ->when($user->role === 'purchasing', fn ($q) => $q->where('type', 'po'))
            ->when($user->role === 'sales' || $user->role === 'finance', fn ($q) => $q->where('type', 'retur'))
            ->when($user->role === 'admin_gudang', fn ($q) => $q->whereIn('type', ['transfer', 'retur']))
            ->select('status', DB::raw('COUNT(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status')
            ->toArray();
        $ctx['approvals'] = $approvalCounts;

        // Financial AR/AP summary (ONLY super_admin, owner, finance, sales/purchasing scoped)
        if (in_array($user->role, ['super_admin', 'owner', 'finance'], true)) {
            $ctx['overdue_invoices'] = DB::table('payments')
                ->whereNull('deleted_at')
                ->where('status', 'overdue')
                ->get(['invoice_no', 'direction', 'party_name', 'total_amount', 'paid_amount', 'due_date'])
                ->toArray();
        }

        return $ctx;
    }

    /**
     * @param array<string, mixed> $context
     */
    private function queryGemini(string $apiKey, User $user, string $question, array $context): string
    {
        $systemPrompt = "Kamu adalah asisten kerja yang ramah, santai, dan membantu di aplikasi StockFlow untuk pengguna dengan peran {$user->role_label}. "
            . "Jawablah dengan bahasa Indonesia sehari-hari yang natural, hangat, dan mudah dipahami orang awam—seperti rekan kerja yang menjelaskan langsung, bukan robot. "
            . "ATURAN PENTING:\n"
            . "1. JANGAN PERNAH menyebut istilah teknis kode/JSON seperti 'can_approve_po', 'allowed_modules', 'full', 'view', 'false', atau tanda backtick (`).\n"
            . "2. Jelaskan hak akses dengan bahasa manusia (contoh: 'Selain membuat Purchase Order, Anda juga bisa memantau stok produk, melihat data mitra supplier, dan mengecek tagihan supplier.').\n"
            . "3. Gunakan angka hanya dari DATA POSTGRESQL di bawah ini, jangan mengarang angka.\n\n"
            . 'DATA POSTGRESQL: ' . json_encode($context, JSON_UNESCAPED_UNICODE);

        $fullPrompt = $systemPrompt . "\n\nPertanyaan pengguna: " . $question;

        try {
            $caBundle = storage_path('certs/cacert.pem');
            $http = Http::timeout(12);
            if (is_file($caBundle)) {
                $http = $http->withOptions(['verify' => $caBundle]);
            }

            $response = $http->post(
                "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key={$apiKey}",
                [
                    'contents' => [
                        ['role' => 'user', 'parts' => [['text' => $fullPrompt]]],
                    ],
                ]
            );

            if ($response->successful()) {
                $text = (string) data_get($response->json(), 'candidates.0.content.parts.0.text', '');
                if ($text !== '') {
                    return $text;
                }
            }
        } catch (\Throwable) {
            // Fall through to Node TLS bridge on Windows XAMPP if PHP cURL CA fails
        }

        try {
            $script = storage_path('scripts/gemini_ask.mjs');
            if (is_file($script)) {
                $process = new Process(['node', $script], null, [
                    'GEMINI_API_KEY' => $apiKey,
                    'SystemRoot' => getenv('SystemRoot') ?: 'C:\\Windows',
                    'PATH' => getenv('PATH') ?: '',
                ]);
                $process->setInput(json_encode(['prompt' => $fullPrompt], JSON_UNESCAPED_UNICODE));
                $process->setTimeout(15);
                $process->run();

                if ($process->isSuccessful()) {
                    return trim($process->getOutput());
                }
            }
        } catch (\Throwable) {
            // Fall back to local grounded engine
        }

        return '';
    }

    /**
     * @param array<string, mixed> $context
     */
    private function buildGroundedFallback(User $user, string $question, array $context): string
    {
        $q = mb_strtolower($question);
        $lines = ["Ringkasan data langsung dari PostgreSQL untuk peran **{$user->role_label}**:"];

        if ((str_contains($q, 'stok') || str_contains($q, 'sku') || str_contains($q, 'menipis') || str_contains($q, 'kritis') || str_contains($q, 'restock')) && isset($context['low_stock_skus'])) {
            $totalSku = $context['total_active_sku'] ?? 0;
            $totalUnits = number_format((int) ($context['total_stock_units'] ?? 0), 0, ',', '.');
            $lines[] = "• Total SKU aktif: **{$totalSku} SKU** ({$totalUnits} unit).";
            $lows = $context['low_stock_skus'];
            if (count($lows) > 0) {
                $lines[] = '• Contoh SKU stok menipis/kritis:';
                foreach (array_slice($lows, 0, 4) as $item) {
                    $lines[] = "  - {$item['sku']} ({$item['name']}): {$item['stock_qty']}/{$item['min_stock']} {$item['unit']} [{$item['warehouse_id']}]";
                }
            }
        } elseif ((str_contains($q, 'jatuh tempo') || str_contains($q, 'overdue') || str_contains($q, 'piutang') || str_contains($q, 'hutang') || str_contains($q, 'faktur')) && isset($context['overdue_invoices'])) {
            $overdue = $context['overdue_invoices'];
            $lines[] = '• Jumlah faktur jatuh tempo (Overdue): **' . count($overdue) . ' faktur**.';
            foreach (array_slice($overdue, 0, 4) as $inv) {
                $sisa = number_format((float) $inv->total_amount - (float) $inv->paid_amount, 0, ',', '.');
                $lines[] = "  - {$inv->invoice_no} ({$inv->party_name}): sisa Rp {$sisa} (jatuh tempo {$inv->due_date})";
            }
        } elseif (str_contains($q, 'persetujuan') || str_contains($q, 'approval') || str_contains($q, 'po') || str_contains($q, 'retur') || str_contains($q, 'transfer')) {
            $app = $context['approvals'] ?? [];
            $pending = $app['pending_approval'] ?? 0;
            $approved = $app['approved'] ?? 0;
            $rejected = $app['rejected'] ?? 0;
            $lines[] = "• Status persetujuan sesuai ruang lingkup Anda: **{$pending} menunggu**, **{$approved} disetujui**, **{$rejected} ditolak**.";
        } else {
            if (isset($context['total_active_sku'])) {
                $lines[] = "• Total SKU: **{$context['total_active_sku']}** · Total Unit: **" . number_format((int) $context['total_stock_units'], 0, ',', '.') . '**';
            }
            $app = $context['approvals'] ?? [];
            $lines[] = '• Antrean Persetujuan: **' . ($app['pending_approval'] ?? 0) . ' menunggu**.';
            if (isset($context['overdue_invoices'])) {
                $lines[] = '• Faktur Jatuh Tempo: **' . count($context['overdue_invoices']) . ' faktur**.';
            }
            $lines[] = '• Tips: Tanyakan tentang *stok menipis*, *antrean persetujuan*, atau *faktur jatuh tempo*.';
        }

        return implode("\n", $lines);
    }

    public function classifyProduct(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'product_name' => ['required', 'string', 'max:180'],
            'corrected_category' => ['nullable', 'string', 'max:80'],
        ]);

        $name = mb_strtolower($validated['product_name']);
        $suggested = str_contains($name, 'air') || str_contains($name, 'teh') || str_contains($name, 'kopi')
            ? 'Minuman Kemasan'
            : (str_contains($name, 'beras') || str_contains($name, 'minyak') || str_contains($name, 'gula')
                ? 'Sembako & Bahan Pokok'
                : 'Makanan Ringan');

        $finalCategory = $validated['corrected_category'] ?? $suggested;
        AuditLogger::record('ai.classify_product', 'ai', $request->user(), 'AiClassification', null, [
            'suggested' => $suggested,
            'final_category' => $finalCategory,
            'human_corrected' => isset($validated['corrected_category']),
        ], $request);

        return response()->json([
            'suggested_category' => $suggested,
            'final_category' => $finalCategory,
            'human_corrected' => isset($validated['corrected_category']),
        ]);
    }

    public function proposeRestockAction(Request $request): JsonResponse
    {
        $validated = $request->validate(['confirm_create' => ['sometimes', 'boolean']]);
        $lowSku = Product::query()->whereColumn('stock_qty', '<=', 'min_stock')->orderBy('stock_qty')->first();

        if (!$lowSku) {
            return response()->json(['message' => 'Semua stok aman, tidak ada usulan restock.']);
        }

        $proposal = [
            'type' => 'po',
            'title' => "Usulan AI Restock {$lowSku->name}",
            'partner_name' => $lowSku->supplier_name ?: 'Supplier Utama',
            'warehouse_id' => $lowSku->warehouse_id,
            'units' => max(10, $lowSku->min_stock * 2),
            'amount' => max(10, $lowSku->min_stock * 2) * (float) $lowSku->unit_price,
            'requires_human_confirmation' => true,
        ];

        if (!($validated['confirm_create'] ?? false)) {
            return response()->json(['status' => 'awaiting_human_approval', 'proposal' => $proposal]);
        }

        $draft = ApprovalRequest::create([
            'code' => 'PO-AI-' . strtoupper(substr(uniqid(), -5)),
            'type' => 'po',
            'title' => $proposal['title'],
            'partner_name' => $proposal['partner_name'],
            'warehouse_id' => $proposal['warehouse_id'],
            'amount' => $proposal['amount'],
            'units' => $proposal['units'],
            'status' => ApprovalRequest::STATUS_DRAFT,
            'requested_by' => $request->user()->id,
        ]);

        return response()->json(['status' => 'created_draft', 'approval' => $draft], 201);
    }
}
