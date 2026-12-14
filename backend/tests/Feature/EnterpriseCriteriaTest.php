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
}
