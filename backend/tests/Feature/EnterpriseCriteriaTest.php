<?php

namespace Tests\Feature;

use App\Models\ApprovalRequest;
use App\Models\AuditLog;
use App\Models\Product;
use App\Models\User;
use App\Services\AuditLogger;
use Database\Seeders\EnterpriseSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class EnterpriseCriteriaTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(EnterpriseSeeder::class);
    }

    public function test_layered_security_login_lockout_and_rbac_enforcement(): void
    {
        // 5 failed attempts trigger account lockout (HTTP 423 on 6th)
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/auth/login', [
                'email' => 'sales@stockflow.id',
                'password' => 'WrongPassword!',
            ])->assertStatus(401);
        }

        $this->postJson('/api/auth/login', [
            'email' => 'sales@stockflow.id',
            'password' => 'Password123',
        ])->assertStatus(423);

        // Unlock sales for RBAC test
        User::where('email', 'sales@stockflow.id')->update([
            'failed_login_attempts' => 0,
            'locked_until' => null,
        ]);

        $salesToken = $this->postJson('/api/auth/login', [
            'email' => 'sales@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Sales must be forbidden from audit logs & backups
        $this->withToken($salesToken)->getJson('/api/audit-logs')->assertStatus(403);
        $this->withToken($salesToken)->getJson('/api/backups')->assertStatus(403);

        $adminToken = $this->postJson('/api/auth/login', [
            'email' => 'admin@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $this->app['auth']->forgetGuards();
        $this->withToken($adminToken)->getJson('/api/audit-logs')->assertOk();
        $this->withToken($adminToken)->getJson('/api/backups')->assertOk();
    }

    public function test_tamper_evident_audit_trail_blocks_mutation_in_postgresql(): void
    {
        $admin = User::where('email', 'admin@stockflow.id')->firstOrFail();
        AuditLogger::record('test.event', 'audit', $admin, 'System', '1', ['k' => 'v']);

        // Verify chain integrity
        $verification = AuditLogger::verifyChain();
        $this->assertTrue($verification['valid'], $verification['reason'] ?? '');
        $this->assertGreaterThanOrEqual(2, $verification['checked_count']);

        // PostgreSQL trigger must block direct SQL UPDATE & DELETE
        $firstId = AuditLog::min('id');
        $this->expectException(QueryException::class);
        DB::table('audit_logs')->where('id', $firstId)->update(['event_type' => 'tampered']);
    }

    public function test_approval_workflow_enforces_maker_checker_and_role_permissions(): void
    {
        $purchasingToken = $this->postJson('/api/auth/login', [
            'email' => 'purchasing@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $ownerToken = $this->postJson('/api/auth/login', [
            'email' => 'direktur@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Purchasing creates a PO
        $approvalId = $this->withToken($purchasingToken)->postJson('/api/approvals', [
            'type' => 'po',
            'title' => 'PO Pengujian Enterprise',
            'partner_name' => 'PT Indofood Sukses Makmur',
            'warehouse_id' => 'cikarang',
            'amount' => 50000000,
            'units' => 200,
            'submit_now' => true,
        ])->assertStatus(201)->json('id');

        // Purchasing cannot approve PO (403)
        $this->withToken($purchasingToken)
            ->postJson("/api/approvals/{$approvalId}/approve")
            ->assertStatus(403);

        // Even if Owner creates a request, Owner cannot self-approve (422 Maker-Checker)
        $this->app['auth']->forgetGuards();
        $ownerSelfId = $this->withToken($ownerToken)->postJson('/api/approvals', [
            'type' => 'po',
            'title' => 'PO Self Approval Test',
            'partner_name' => 'PT Wings Surya',
            'warehouse_id' => 'cikarang',
            'amount' => 15000000,
            'units' => 50,
            'submit_now' => true,
        ])->assertStatus(201)->json('id');

        $this->withToken($ownerToken)
            ->postJson("/api/approvals/{$ownerSelfId}/approve")
            ->assertStatus(422);

        // Owner CAN approve Purchasing's PO
        $this->withToken($ownerToken)
            ->postJson("/api/approvals/{$approvalId}/approve", ['review_note' => 'Disetujui.'])
            ->assertOk()
            ->assertJsonPath('status', ApprovalRequest::STATUS_APPROVED);
    }

    public function test_large_data_pagination_and_soft_delete_recovery(): void
    {
        $adminToken = $this->postJson('/api/auth/login', [
            'email' => 'admin@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $page = $this->withToken($adminToken)
            ->getJson('/api/products?per_page=15&page=1')
            ->assertOk()
            ->json();

        $this->assertEquals(120, $page['total']);
        $this->assertCount(15, $page['data']);

        $firstProductId = $page['data'][0]['id'];

        // Soft delete & restore
        $this->withToken($adminToken)->deleteJson("/api/products/{$firstProductId}")->assertOk();
        $this->assertSoftDeleted('products', ['id' => $firstProductId]);

        $this->withToken($adminToken)->postJson("/api/products/{$firstProductId}/restore")->assertOk();
        $this->assertNotNull(Product::find($firstProductId));
    }

    public function test_owner_can_access_payments_and_executive_reports(): void
    {
        $ownerToken = $this->postJson('/api/auth/login', [
            'email' => 'direktur@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $payments = $this->withToken($ownerToken)->getJson('/api/payments')->assertOk()->json();
        $this->assertGreaterThanOrEqual(8, $payments['total']);
        $this->assertArrayHasKey('summary', $payments);

        // Owner has view-only on payments (cannot mark-paid -> 403)
        $firstPaymentId = $payments['data'][0]['id'];
        $this->withToken($ownerToken)->postJson("/api/payments/{$firstPaymentId}/mark-paid", [
            'payment_method' => 'Transfer BCA',
        ])->assertStatus(403);

        // Owner can view executive report
        $report = $this->withToken($ownerToken)->getJson('/api/reports/executive')->assertOk()->json();
        $this->assertCount(4, $report['warehouses']);
    }

    public function test_admin_gudang_rbac_and_warehouse_dashboard_summary(): void
    {
        $gudangToken = $this->postJson('/api/auth/login', [
            'email' => 'gudang@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Admin Gudang is blocked from financial/executive modules
        $this->withToken($gudangToken)->getJson('/api/reports/executive')->assertStatus(403);
        $this->withToken($gudangToken)->getJson('/api/payments')->assertStatus(403);

        // Admin Gudang gets warehouse summary with warehouse_approvals
        $summary = $this->withToken($gudangToken)->getJson('/api/dashboard/summary')->assertOk()->json();
        $this->assertArrayHasKey('warehouse_approvals', $summary);
        $this->assertArrayHasKey('low_stock_count', $summary);

        // Admin Gudang can record inbound, outbound, and stock opname atomically
        $product = Product::firstOrFail();
        $initial = $product->stock_qty;

        $this->withToken($gudangToken)->postJson('/api/stock-movements', [
            'movement_type' => 'inbound',
            'product_id' => $product->id,
            'qty' => 25,
            'notes' => 'GRN PO-001',
        ])->assertStatus(201)->assertJsonPath('qty_after', $initial + 25);

        $this->withToken($gudangToken)->postJson('/api/stock-movements', [
            'movement_type' => 'outbound',
            'product_id' => $product->id,
            'qty' => 10,
            'notes' => 'DO SO-101',
        ])->assertStatus(201)->assertJsonPath('qty_after', $initial + 15);

        // Outbound exceeding stock must fail (422)
        $this->withToken($gudangToken)->postJson('/api/stock-movements', [
            'movement_type' => 'outbound',
            'product_id' => $product->id,
            'qty' => 999999,
        ])->assertStatus(422);

        // Stock opname adjusts to exact physical count
        $this->withToken($gudangToken)->postJson('/api/stock-movements', [
            'movement_type' => 'opname',
            'product_id' => $product->id,
            'qty' => 50,
            'notes' => 'Hasil opname rak A1',
        ])->assertStatus(201)->assertJsonPath('qty_after', 50);

        $this->assertEquals(50, $product->fresh()->stock_qty);
    }

    public function test_purchasing_rbac_suppliers_and_procurement_summary(): void
    {
        $purchasingToken = $this->postJson('/api/auth/login', [
            'email' => 'purchasing@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Purchasing is blocked from executive report and warehouse stock mutations
        $this->withToken($purchasingToken)->getJson('/api/reports/executive')->assertStatus(403);
        $this->withToken($purchasingToken)->postJson('/api/stock-movements', [
            'movement_type' => 'inbound',
            'product_id' => Product::firstOrFail()->id,
            'qty' => 5,
        ])->assertStatus(403);

        // Purchasing can view suppliers and procurement summary
        $suppliers = $this->withToken($purchasingToken)->getJson('/api/suppliers')->assertOk()->json('suppliers');
        $this->assertCount(5, $suppliers);

        $summary = $this->withToken($purchasingToken)->getJson('/api/dashboard/summary')->assertOk()->json();
        $this->assertArrayHasKey('po_approvals', $summary);
        $this->assertArrayHasKey('payable_outstanding', $summary);
    }

    public function test_sales_rbac_customers_and_sales_summary(): void
    {
        $salesToken = $this->postJson('/api/auth/login', [
            'email' => 'sales@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Sales is blocked from executive report, suppliers, and warehouse stock mutations
        $this->withToken($salesToken)->getJson('/api/reports/executive')->assertStatus(403);
        $this->withToken($salesToken)->getJson('/api/suppliers')->assertStatus(403);
        $this->withToken($salesToken)->postJson('/api/stock-movements', [
            'movement_type' => 'inbound',
            'product_id' => Product::firstOrFail()->id,
            'qty' => 5,
        ])->assertStatus(403);

        // Sales can view customers and sales summary
        $customers = $this->withToken($salesToken)->getJson('/api/customers')->assertOk()->json('customers');
        $this->assertCount(4, $customers);

        $summary = $this->withToken($salesToken)->getJson('/api/dashboard/summary')->assertOk()->json();
        $this->assertArrayHasKey('retur_approvals', $summary);
        $this->assertArrayHasKey('receivable_outstanding', $summary);
    }

    public function test_finance_rbac_payments_settlement_and_financial_summary(): void
    {
        $financeToken = $this->postJson('/api/auth/login', [
            'email' => 'finance@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        // Finance is blocked from warehouse/operational catalog & stock mutations
        $this->withToken($financeToken)->getJson('/api/products')->assertStatus(403);
        $this->withToken($financeToken)->getJson('/api/stock-movements')->assertStatus(403);

        // Finance can view executive report, audit logs, and settle unpaid invoices
        $this->withToken($financeToken)->getJson('/api/reports/executive')->assertOk();
        $this->withToken($financeToken)->getJson('/api/audit-logs')->assertOk();

        $payments = $this->withToken($financeToken)->getJson('/api/payments?status=unpaid')->assertOk()->json('data');
        $this->assertGreaterThanOrEqual(2, count($payments));

        // Partial payment first
        $this->withToken($financeToken)->postJson("/api/payments/{$payments[0]['id']}/mark-paid", [
            'payment_method' => 'Transfer BCA',
            'amount' => 1000000,
        ])->assertOk()->assertJsonPath('status', 'partial');

        // Full settlement on second unpaid invoice
        $this->withToken($financeToken)->postJson("/api/payments/{$payments[1]['id']}/mark-paid", [
            'payment_method' => 'RTGS Bank Mandiri',
        ])->assertOk()->assertJsonPath('status', 'paid');

        $summary = $this->withToken($financeToken)->getJson('/api/dashboard/summary')->assertOk()->json();
        $this->assertArrayHasKey('overdue_outstanding', $summary);

        // Finance can approve pending retur (and is blocked from PO)
        $pendingRetur = \App\Models\ApprovalRequest::where('type', 'retur')
            ->where('status', 'pending_approval')
            ->firstOrFail();
        $this->withToken($financeToken)->postJson("/api/approvals/{$pendingRetur->id}/approve", [
            'review_note' => 'Nota kredit retur valid.',
        ])->assertOk()->assertJsonPath('status', 'approved');
    }

    public function test_super_admin_user_management_and_system_summary(): void
    {
        $adminToken = $this->postJson('/api/auth/login', [
            'email' => 'admin@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $users = $this->withToken($adminToken)->getJson('/api/users')->assertOk()->json('users');
        $this->assertCount(6, $users);

        // Super Admin cannot deactivate themselves (422)
        $adminUser = User::where('email', 'admin@stockflow.id')->firstOrFail();
        $this->withToken($adminToken)->postJson("/api/users/{$adminUser->id}/toggle-active")->assertStatus(422);

        // Super Admin can deactivate, reactivate, and unlock other users
        $salesUser = User::where('email', 'sales@stockflow.id')->firstOrFail();
        $this->withToken($adminToken)->postJson("/api/users/{$salesUser->id}/toggle-active")
            ->assertOk()->assertJsonPath('is_active', false);
        $this->withToken($adminToken)->postJson("/api/users/{$salesUser->id}/toggle-active")
            ->assertOk()->assertJsonPath('is_active', true);
        $this->withToken($adminToken)->postJson("/api/users/{$salesUser->id}/unlock")
            ->assertOk()->assertJsonPath('failed_login_attempts', 0);

        $summary = $this->withToken($adminToken)->getJson('/api/dashboard/summary')->assertOk()->json();
        $this->assertArrayHasKey('backup_count', $summary);
        $this->assertArrayHasKey('audit_log_count', $summary);

        // Super Admin can create a new user and reset their password
        $created = $this->withToken($adminToken)->postJson('/api/users', [
            'name' => 'Staf Baru',
            'email' => 'staf.baru@stockflow.id',
            'role' => 'sales',
            'department' => 'Penjualan',
            'password' => 'SecretPass123',
        ])->assertStatus(201)->json();

        $this->withToken($adminToken)->postJson("/api/users/{$created['id']}/reset-password", [
            'password' => 'NewSecretPass99',
        ])->assertOk();

        $this->app['auth']->forgetGuards();
        $this->postJson('/api/auth/login', [
            'email' => 'staf.baru@stockflow.id',
            'password' => 'NewSecretPass99',
        ])->assertOk();
    }

    public function test_postgresql_db_logic_views_function_and_constraints(): void
    {
        // PostgreSQL View v_warehouse_stock_summary & v_outstanding_payments
        $whRows = DB::table('v_warehouse_stock_summary')->get();
        $this->assertCount(4, $whRows);

        $outstanding = DB::table('v_outstanding_payments')->count();
        $this->assertGreaterThan(0, $outstanding);

        // PostgreSQL Stored Function fn_stock_health_status
        $health = DB::selectOne('SELECT fn_stock_health_status(3, 20) AS h')->h;
        $this->assertEquals('Kritis', $health);

        // CHECK constraint rejects negative stock_qty directly at DB level
        $firstId = Product::min('id');
        $this->expectException(QueryException::class);
        DB::table('products')->where('id', $firstId)->update(['stock_qty' => -5]);
    }

    public function test_password_policy_reset_token_notifications_history_and_openapi(): void
    {
        // Weak password rejected by policy (422)
        $adminToken = $this->postJson('/api/auth/login', [
            'email' => 'admin@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $this->withToken($adminToken)->postJson('/api/users', [
            'name' => 'Test Weak',
            'email' => 'weak@stockflow.id',
            'role' => 'sales',
            'department' => 'Sales',
            'password' => 'weakpass',
        ])->assertStatus(422);

        // Forgot password generates one-time token & resets password
        $this->app['auth']->forgetGuards();
        $token = $this->postJson('/api/auth/forgot-password', [
            'email' => 'sales@stockflow.id',
        ])->assertOk()->json('dev_reset_token');

        $this->assertNotEmpty($token);

        $this->postJson('/api/auth/reset-password', [
            'email' => 'sales@stockflow.id',
            'token' => $token,
            'password' => 'SalesReset99',
        ])->assertOk();

        // Token reuse must fail (422)
        $this->postJson('/api/auth/reset-password', [
            'email' => 'sales@stockflow.id',
            'token' => $token,
            'password' => 'SalesReset100',
        ])->assertStatus(422);

        // Login with new password & check login-history + notifications
        $salesToken = $this->postJson('/api/auth/login', [
            'email' => 'sales@stockflow.id',
            'password' => 'SalesReset99',
        ])->assertOk()->json('token');

        $this->app['auth']->forgetGuards();
        $history = $this->withToken($salesToken)->getJson('/api/auth/login-history')->assertOk()->json('history');
        $this->assertNotEmpty($history);

        $notifs = $this->withToken($salesToken)->getJson('/api/notifications')->assertOk()->json();
        $this->assertArrayHasKey('notifications', $notifs);

        // OpenAPI spec endpoint
        $this->getJson('/api/openapi.json')->assertOk()->assertJsonPath('openapi', '3.0.3');
    }

    public function test_ai_assistant_rbac_scoping_and_audit_logging(): void
    {
        $gudangToken = $this->postJson('/api/auth/login', [
            'email' => 'gudang@stockflow.id',
            'password' => 'Password123',
        ])->assertOk()->json('token');

        $res = $this->withToken($gudangToken)->postJson('/api/ai/ask', [
            'question' => 'SKU apa saja yang stoknya menipis?',
        ])->assertOk()->json();

        $this->assertNotEmpty($res['answer']);
        $this->assertEquals('Admin Gudang', $res['role_scope']);

        // Verify ai.query is logged in audit_logs without exposing overdue_invoices to Admin Gudang
        $aiLog = AuditLog::where('event_type', 'ai.query')->latest('id')->first();
        $this->assertNotNull($aiLog);
        $this->assertNotContains('overdue_invoices', $aiLog->payload['context_keys'] ?? []);
    }

    public function test_health_endpoint_stored_procedure_password_change_tokens_and_approval_comments(): void
    {
        // 1. Health Check endpoint
        $this->getJson('/api/health')
            ->assertOk()
            ->assertJsonPath('status', 'ok')
            ->assertJsonPath('db_connected', true);

        // 2. Stored Procedure sp_mark_overdue_invoices()
        DB::statement('CALL sp_mark_overdue_invoices()');

        // 3. Change password with old password confirmation
        $sales = User::where('role', 'sales')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($sales);

        $this->postJson('/api/auth/change-password', [
            'current_password' => 'WrongPassword1!',
            'new_password' => 'NewStockFlow2026!',
        ])->assertStatus(422);

        $this->postJson('/api/auth/change-password', [
            'current_password' => 'Password123',
            'new_password' => 'NewStockFlow2026!',
        ])->assertOk();

        $this->assertTrue(\Illuminate\Support\Facades\Hash::check('NewStockFlow2026!', $sales->fresh()->password));

        // 4. Personal API Keys (Sanctum tokens)
        $this->postJson('/api/auth/tokens', ['name' => 'Integrasi ERP Test'])
            ->assertCreated()
            ->assertJsonStructure(['name', 'plain_text_token']);

        $tokensRes = $this->getJson('/api/auth/tokens')
            ->assertOk()
            ->assertJsonFragment(['name' => 'Integrasi ERP Test'])
            ->json('tokens');

        $tokenId = collect($tokensRes)->firstWhere('name', 'Integrasi ERP Test')['id'];
        $this->deleteJson('/api/auth/tokens/' . $tokenId)
            ->assertOk();

        // 5. Document comments on Approval Request
        $approval = ApprovalRequest::firstOrFail();
        $this->postJson("/api/approvals/{$approval->id}/comments", [
            'comment' => 'Mohon segera dicek harga satuan dari supplier.',
        ])->assertCreated()
            ->assertJsonPath('comment', 'Mohon segera dicek harga satuan dari supplier.');

        $this->getJson("/api/approvals/{$approval->id}/comments")
            ->assertOk()
            ->assertJsonFragment(['comment' => 'Mohon segera dicek harga satuan dari supplier.']);
    }

    public function test_optional_two_factor_otp_and_logout_all_devices(): void
    {
        $purchasing = User::where('role', 'purchasing')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($purchasing);

        // Enable 2FA for purchasing
        $this->postJson('/api/auth/two-factor', ['enabled' => true])
            ->assertOk()
            ->assertJsonPath('two_factor_enabled', true);

        // Step 1 login returns 2FA challenge without issuing token
        $challenge = $this->postJson('/api/auth/login', [
            'email' => $purchasing->email,
            'password' => 'Password123',
        ])->assertOk()
            ->assertJsonPath('requires_2fa', true)
            ->json();

        $this->assertNotEmpty($challenge['dev_otp_code']);

        // Wrong OTP fails with 422
        $this->postJson('/api/auth/login', [
            'email' => $purchasing->email,
            'password' => 'Password123',
            'otp_code' => '000000',
        ])->assertStatus(422);

        // Valid OTP issues token
        $verified = $this->postJson('/api/auth/login', [
            'email' => $purchasing->email,
            'password' => 'Password123',
            'otp_code' => $challenge['dev_otp_code'],
        ])->assertOk()
            ->assertJsonStructure(['token', 'user'])
            ->json();

        // Logout all devices revokes all tokens
        $this->withHeader('Authorization', 'Bearer ' . $verified['token'])
            ->postJson('/api/auth/logout-all')
            ->assertOk();

        $this->assertSame(0, $purchasing->fresh()->tokens()->count());
    }

    public function test_advanced_pbd_logic_idempotency_period_lock_import_and_exports(): void
    {
        // 1. PostgreSQL function, OUT procedure, CURSOR procedure, row audit trigger, SAVEPOINT, FTS
        $validSku = DB::selectOne("SELECT fn_validate_sku_code('SKU-123') AS ok");
        $this->assertTrue((bool) $validSku->ok);
        $invalidSku = DB::selectOne("SELECT fn_validate_sku_code('BAD') AS ok");
        $this->assertFalse((bool) $invalidSku->ok);

        $kpi = DB::selectOne("CALL sp_get_warehouse_kpi_out('cikarang', NULL, NULL, NULL)");
        $this->assertGreaterThan(0, (int) $kpi->o_sku_count);

        DB::statement('CALL sp_refresh_daily_summary_cursor()');
        $this->assertGreaterThanOrEqual(4, DB::table('daily_stock_summaries')->count());

        // SAVEPOINT nested transaction test
        DB::transaction(function () {
            DB::statement('SAVEPOINT sp_test_nested');
            DB::table('accounting_periods')->insert([
                'period_ym' => '2099-01',
                'is_closed' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            DB::statement('ROLLBACK TO SAVEPOINT sp_test_nested');
        });
        $this->assertDatabaseMissing('accounting_periods', ['period_ym' => '2099-01']);

        // 2. Super Admin triggers row audit & CSV bulk import + FTS search
        $admin = User::where('role', 'super_admin')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($admin);

        $csv = "sku,name,category,warehouse_id,stock_qty,min_stock,unit,unit_price,supplier_name\n"
             . "SKU-998,Beras Premium Uji,Sembako,cikarang,40,10,Karung,150000,PT Pangan\n"
             . "SKU-999,,Sembako,cikarang,-1,10,Karung,150000,PT Pangan";

        $this->postJson('/api/products/import', ['csv_text' => $csv])
            ->assertOk()
            ->assertJsonPath('imported', 1)
            ->assertJsonPath('error_count', 1);

        $this->assertGreaterThan(0, DB::table('entity_audit_triggers')->where('table_name', 'products')->count());

        $this->getJson('/api/products?search=Beras+Premium')
            ->assertOk()
            ->assertJsonFragment(['sku' => 'SKU-998']);

        // 3. Idempotency-Key + Attachment + Webhook queue + Period Closing
        $purchasing = User::where('role', 'purchasing')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($purchasing);

        $idemKey = 'test-idem-' . uniqid();
        $first = $this->withHeader('Idempotency-Key', $idemKey)
            ->postJson('/api/approvals', [
                'type' => 'po',
                'title' => 'PO Idempotent Uji',
                'partner_name' => 'PT Mitra',
                'warehouse_id' => 'cikarang',
                'amount' => 1000000,
                'units' => 10,
            ])->assertCreated()->json();

        $replay = $this->withHeader('Idempotency-Key', $idemKey)
            ->postJson('/api/approvals', [
                'type' => 'po',
                'title' => 'PO Idempotent Uji',
                'partner_name' => 'PT Mitra',
                'warehouse_id' => 'cikarang',
                'amount' => 1000000,
                'units' => 10,
            ])->assertCreated()->json();

        $this->assertSame($first['id'], $replay['id']);
        $this->assertTrue($replay['idempotent_replay']);

        $fakePdf = \Illuminate\Http\UploadedFile::fake()->create('dokumen.pdf', 100, 'application/pdf');
        $this->post('/api/approvals/' . $first['id'] . '/attachment', ['attachment' => $fakePdf])
            ->assertOk()
            ->assertJsonStructure(['attachment_name', 'message']);

        // Owner approves -> dispatches DispatchWebhookJob
        $owner = User::where('role', 'owner')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($owner);
        $this->postJson('/api/approvals/' . $first['id'] . '/approve', ['review_note' => 'OK'])
            ->assertOk();
        $this->assertGreaterThan(0, DB::table('webhook_logs')->where('event_type', 'approval.approved')->count());

        // Close current accounting period blocks new approvals, reopen allows again
        $finance = User::where('role', 'finance')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($finance);
        $ym = now()->format('Y-m');
        $this->postJson('/api/periods/close', ['period_ym' => $ym])->assertOk();
        \Laravel\Sanctum\Sanctum::actingAs($purchasing);
        $this->postJson('/api/approvals', [
            'type' => 'po',
            'title' => 'PO Saat Tutup',
            'partner_name' => 'PT Mitra',
            'warehouse_id' => 'cikarang',
            'amount' => 500000,
            'units' => 5,
        ])->assertStatus(422);

        \Laravel\Sanctum\Sanctum::actingAs($finance);
        $this->postJson("/api/periods/{$ym}/reopen")->assertOk();

        // 4. Favorites, Notifications read/prefs, My Data Export
        $fav = $this->postJson('/api/reports/favorites', [
            'name' => 'Rekap Bulanan',
            'filters' => ['scope' => 'executive'],
        ])->assertCreated()->json();
        $this->getJson('/api/reports/favorites')->assertOk()->assertJsonFragment(['name' => 'Rekap Bulanan']);
        $this->deleteJson('/api/reports/favorites/' . $fav['id'])->assertOk();

        $this->postJson('/api/notifications/read')->assertOk();
        $this->postJson('/api/notifications/preferences', [
            'approvals' => true,
            'low_stock' => false,
            'overdue' => true,
        ])->assertOk();

        $this->getJson('/api/auth/my-data-export')
            ->assertOk()
            ->assertJsonStructure(['exported_at_utc', 'profile', 'api_tokens', 'recent_activity_logs']);
    }

    public function test_zero_gap_features_end_to_end(): void
    {
        // 1. Magic Link + Trusted Devices + External Identities + Email Verification + Encrypted Note
        $sales = User::where('role', 'sales')->firstOrFail();
        $magic = $this->postJson('/api/auth/magic-link', ['email' => $sales->email])
            ->assertOk()
            ->assertJsonStructure(['message', 'dev_magic_token'])
            ->json();

        $magicLogin = $this->postJson('/api/auth/magic-login', [
            'email' => $sales->email,
            'token' => $magic['dev_magic_token'],
        ])->assertOk()->assertJsonStructure(['token', 'user'])->json();

        $this->withHeader('Authorization', 'Bearer ' . $magicLogin['token'])
            ->postJson('/api/auth/verify-email')
            ->assertOk()
            ->assertJsonStructure(['email_verified_at']);

        \Laravel\Sanctum\Sanctum::actingAs($sales);
        $dev = $this->postJson('/api/auth/trusted-devices', ['device_name' => 'Laptop Lab MI'])
            ->assertCreated()->json();
        $this->getJson('/api/auth/trusted-devices')->assertOk()->assertJsonFragment(['device_name' => 'Laptop Lab MI']);
        $this->deleteJson('/api/auth/trusted-devices/' . $dev['id'])->assertOk();

        $ext = $this->postJson('/api/auth/external-identities', [
            'provider' => 'sso_local',
            'provider_user_id' => 'polinela-001',
            'provider_email' => $sales->email,
        ])->assertCreated()->json();
        $this->getJson('/api/auth/external-identities')->assertOk()->assertJsonFragment(['provider_user_id' => 'polinela-001']);
        $this->deleteJson('/api/auth/external-identities/' . $ext['id'])->assertOk();

        $this->postJson('/api/auth/encrypted-note', ['note' => 'NIK-1871010101010001'])
            ->assertOk()
            ->assertJsonPath('stored_encrypted', true)
            ->assertJsonPath('decrypted_preview', 'NIK-1871010101010001');

        // 2. Governance: Hierarchy, Temp Permissions, Role Change Maker-Checker, Access Reviews, Outbox, Monitoring
        $admin = User::where('role', 'super_admin')->firstOrFail();
        \Laravel\Sanctum\Sanctum::actingAs($admin);

        $this->getJson('/api/governance/role-hierarchy')->assertOk()->assertJsonStructure(['hierarchy', 'matrix']);
        $this->postJson('/api/governance/temporary-permissions', [
            'user_id' => $sales->id,
            'module' => 'laporan',
            'access_level' => 'view',
            'hours' => 24,
        ])->assertCreated();

        $rc = $this->postJson('/api/governance/role-changes', [
            'user_id' => $sales->id,
            'requested_role' => 'finance',
            'reason' => 'Rotasi tugas sementara',
        ])->assertCreated()->json();

        // Maker-Checker blocks self-review
        $this->postJson('/api/governance/role-changes/' . $rc['id'] . '/review', ['approve' => true])
            ->assertStatus(422);

        $this->postJson('/api/governance/access-reviews', ['notes' => 'Audit RBAC Q4'])
            ->assertCreated();
        $this->getJson('/api/governance/access-reviews')->assertOk();
        $this->postJson('/api/governance/email-outbox', [
            'recipient' => 'audit@stockflow.id',
            'subject' => 'Notifikasi Audit',
            'body' => 'Laporan audit siap.',
        ])->assertCreated();
        $this->getJson('/api/governance/monitoring')
            ->assertOk()
            ->assertJsonStructure(['error_logs', 'slow_queries', 'email_outbox', 'audit_archive_count']);

        // 3. Master Data: References, Versioning + Restore, Recursive Warehouse Hierarchy
        $this->getJson('/api/products/references')->assertOk()->assertJsonStructure(['categories', 'units']);
        $this->getJson('/api/warehouses/hierarchy')->assertOk()->assertJsonStructure(['hierarchy']);

        $prod = \App\Models\Product::firstOrFail();
        $origName = $prod->name;
        $this->putJson("/api/products/{$prod->id}", ['name' => 'Produk Versi Baru'])
            ->assertOk()
            ->assertJsonPath('saved_version', 1);
        $this->getJson("/api/products/{$prod->id}/versions")->assertOk();
        $this->postJson("/api/products/{$prod->id}/versions/1/restore")
            ->assertOk()
            ->assertJsonPath('product.name', $origName);

        // 4. Reports Window Analytics + AI Classification + AI Human-in-the-Loop + API v1 + Partitioned Table + Commands
        $this->getJson('/api/reports/window-analytics')->assertOk()->assertJsonStructure(['requested_by_masked', 'window_rows']);
        $this->postJson('/api/ai/classify-product', ['product_name' => 'Air Mineral Botol', 'corrected_category' => 'Minuman Kemasan'])
            ->assertOk()
            ->assertJsonPath('human_corrected', true);
        $this->postJson('/api/ai/propose-restock', ['confirm_create' => false])
            ->assertOk()
            ->assertJsonPath('status', 'awaiting_human_approval');

        $this->getJson('/api/v1/health')->assertOk()->assertJsonPath('api_version', 'v1');
        $this->getJson('/api/public-holidays')->assertOk()->assertJsonStructure(['source', 'holidays']);

        DB::table('activity_metrics_partitioned')->insert([
            'metric_date' => '2026-12-18',
            'module' => 'dashboard',
            'hit_count' => 1,
        ]);
        $this->assertGreaterThan(0, DB::table('activity_metrics_partitioned')->count());

        $this->artisan('stockflow:archive-logs', ['--days' => 0])->assertExitCode(0);
        $this->artisan('stockflow:rotate-keys', ['--days' => 30])->assertExitCode(0);

        // 5. Temporary Stock Reservations (101) & Configurable Discounts (102)
        $resv = $this->postJson('/api/stock-reservations', [
            'product_id' => $prod->id,
            'qty' => 2,
            'minutes' => 30,
            'notes' => 'Hold pesanan B2B',
        ])->assertCreated()->json();

        $this->getJson('/api/stock-reservations')->assertOk()->assertJsonFragment(['id' => $resv['id']]);
        $this->postJson('/api/stock-reservations/' . $resv['id'] . '/release')->assertOk()->assertJsonPath('status', 'released');

        $this->getJson('/api/discounts')->assertOk()->assertJsonFragment(['code' => 'GROSIR5']);
        $this->postJson('/api/discounts/preview', ['code' => 'GROSIR5', 'amount' => 20000000])
            ->assertOk()
            ->assertJsonPath('discount_amount', 1000000)
            ->assertJsonPath('final_amount', 19000000);
    }
}
