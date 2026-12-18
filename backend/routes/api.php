<?php

use App\Http\Controllers\Api\AccountingPeriodController;
use App\Http\Controllers\Api\AiAssistantController;
use App\Http\Controllers\Api\ApprovalController;
use App\Http\Controllers\Api\AuditLogController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BackupController;
use App\Http\Controllers\Api\CustomerController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\GovernanceController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\OpenApiController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\ReservationDiscountController;
use App\Http\Controllers\Api\StockMovementController;
use App\Http\Controllers\Api\SupplierController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    $dbOk = false;
    try {
        DB::select('SELECT 1');
        $dbOk = true;
    } catch (\Throwable) {
        $dbOk = false;
    }

    return response()->json([
        'status' => $dbOk ? 'ok' : 'degraded',
        'database' => DB::getDriverName(),
        'db_connected' => $dbOk,
        'cache_driver' => config('cache.default'),
        'timestamp_utc' => now('UTC')->toIso8601String(),
    ], $dbOk ? 200 : 503);
});

Route::get('/openapi.json', [OpenApiController::class, 'spec']);

Route::prefix('auth')->group(function () {
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
    Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:5,1');
    Route::post('/reset-password', [AuthController::class, 'resetPasswordWithToken'])->middleware('throttle:5,1');
    Route::post('/magic-link', [AuthController::class, 'sendMagicLink'])->middleware('throttle:5,1');
    Route::post('/magic-login', [AuthController::class, 'loginWithMagicLink'])->middleware('throttle:10,1');

    Route::middleware('auth:sanctum')->group(function () {
        Route::get('/me', [AuthController::class, 'me']);
        Route::get('/login-history', [AuthController::class, 'loginHistory']);
        Route::post('/change-password', [AuthController::class, 'changePassword']);
        Route::post('/verify-email', [AuthController::class, 'verifyEmail']);
        Route::get('/trusted-devices', [AuthController::class, 'trustedDevices']);
        Route::post('/trusted-devices', [AuthController::class, 'registerTrustedDevice']);
        Route::delete('/trusted-devices/{id}', [AuthController::class, 'revokeTrustedDevice']);
        Route::get('/external-identities', [AuthController::class, 'externalIdentities']);
        Route::post('/external-identities', [AuthController::class, 'linkExternalIdentity']);
        Route::delete('/external-identities/{id}', [AuthController::class, 'unlinkExternalIdentity']);
        Route::post('/encrypted-note', [AuthController::class, 'updateEncryptedNote']);
        Route::post('/delete-my-account', [AuthController::class, 'deleteMyAccount']);
        Route::get('/tokens', [AuthController::class, 'listTokens']);
        Route::post('/tokens', [AuthController::class, 'createApiToken']);
        Route::delete('/tokens/{id}', [AuthController::class, 'revokeToken']);
        Route::post('/two-factor', [AuthController::class, 'toggleTwoFactor']);
        Route::get('/my-data-export', [AuthController::class, 'myDataExport']);
        Route::post('/logout-all', [AuthController::class, 'logoutAll']);
        Route::post('/logout', [AuthController::class, 'logout']);
    });
});

Route::middleware(['auth:sanctum', 'throttle:120,1'])->group(function () {
    Route::post('/ai/ask', [AiAssistantController::class, 'ask'])->middleware('throttle:20,1');
    Route::post('/ai/classify-product', [AiAssistantController::class, 'classifyProduct'])->middleware('throttle:20,1');
    Route::post('/ai/propose-restock', [AiAssistantController::class, 'proposeRestockAction'])->middleware('throttle:20,1');
    Route::get('/public-holidays', [GovernanceController::class, 'publicHolidaysCached']);
    Route::get('/products/references', [ProductController::class, 'references']);
    Route::get('/warehouses/hierarchy', [ProductController::class, 'warehouseHierarchy']);
    Route::put('/products/{product}', [ProductController::class, 'update'])->middleware('role.module:produk,full');
    Route::get('/products/{product}/versions', [ProductController::class, 'versions'])->middleware('role.module:produk,view');
    Route::post('/products/{product}/versions/{versionNo}/restore', [ProductController::class, 'restoreVersion'])->middleware('role.module:produk,full');
    Route::get('/reports/window-analytics', [ReportController::class, 'windowAnalytics'])->middleware('role.module:laporan,view');
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::post('/notifications/read', [NotificationController::class, 'markRead']);
    Route::post('/notifications/preferences', [NotificationController::class, 'updatePreferences']);
    Route::get('/dashboard/summary', [DashboardController::class, 'summary'])
        ->middleware('role.module:dashboard,view');

    // Products (with soft-delete recovery & server-side pagination & CSV import)
    Route::get('/products', [ProductController::class, 'index'])
        ->middleware('role.module:produk,view');
    Route::post('/products', [ProductController::class, 'store'])
        ->middleware('role.module:produk,full');
    Route::post('/products/import', [ProductController::class, 'importCsv'])
        ->middleware('role.module:produk,full');
    Route::delete('/products/{product}', [ProductController::class, 'destroy'])
        ->middleware('role.module:produk,full');
    Route::post('/products/{id}/restore', [ProductController::class, 'restore'])
        ->middleware('role.module:produk,full');

    // Approval Workflows (Maker-Checker enforced in controller)
    Route::get('/approvals', [ApprovalController::class, 'index']);
    Route::post('/approvals', [ApprovalController::class, 'store']);
    Route::post('/approvals/{approval}/submit', [ApprovalController::class, 'submit']);
    Route::post('/approvals/{approval}/approve', [ApprovalController::class, 'approve']);
    Route::post('/approvals/{approval}/reject', [ApprovalController::class, 'reject']);
    Route::get('/approvals/{approval}/comments', [ApprovalController::class, 'comments']);
    Route::post('/approvals/{approval}/comments', [ApprovalController::class, 'addComment']);
    Route::post('/approvals/{approval}/attachment', [ApprovalController::class, 'uploadAttachment']);
    Route::get('/approvals/{approval}/attachment', [ApprovalController::class, 'downloadAttachment']);

    // Tamper-Evident Immutable Audit Trail
    Route::get('/audit-logs', [AuditLogController::class, 'index'])
        ->middleware('role.module:audit,view');
    Route::get('/audit-logs/verify', [AuditLogController::class, 'verify'])
        ->middleware('role.module:audit,view');

    // Disaster Recovery Backups
    Route::get('/backups', [BackupController::class, 'index'])
        ->middleware('role.module:backup,view');
    Route::post('/backups', [BackupController::class, 'store'])
        ->middleware('role.module:backup,full');
    Route::post('/backups/{filename}/verify', [BackupController::class, 'verify'])
        ->middleware('role.module:backup,view');
    Route::get('/backups/{filename}/download', [BackupController::class, 'download'])
        ->middleware('role.module:backup,full');

    // Payments (AR/AP) & Executive Reports
    Route::get('/payments', [PaymentController::class, 'index'])
        ->middleware('role.module:pembayaran,view');
    Route::post('/payments/{payment}/mark-paid', [PaymentController::class, 'markPaid'])
        ->middleware('role.module:pembayaran,full');
    Route::get('/reports/executive', [ReportController::class, 'executive'])
        ->middleware('role.module:laporan,view');
    Route::get('/reports/daily-summaries', [ReportController::class, 'dailySummaries'])
        ->middleware('role.module:laporan,view');
    Route::get('/reports/favorites', [ReportController::class, 'favorites']);
    Route::post('/reports/favorites', [ReportController::class, 'saveFavorite']);
    Route::delete('/reports/favorites/{id}', [ReportController::class, 'deleteFavorite']);

    // Accounting Period Closing
    Route::get('/periods', [AccountingPeriodController::class, 'index'])
        ->middleware('role.module:pembayaran,view');
    Route::post('/periods/close', [AccountingPeriodController::class, 'close'])
        ->middleware('role.module:pembayaran,full');
    Route::post('/periods/{periodYm}/reopen', [AccountingPeriodController::class, 'reopen'])
        ->middleware('role.module:pembayaran,full');

    // Warehouse Stock Movements (Inbound, Outbound, Opname)
    Route::get('/stock-movements', [StockMovementController::class, 'index'])
        ->middleware('role.module:persediaan,view');
    Route::post('/stock-movements', [StockMovementController::class, 'store'])
        ->middleware('role.module:persediaan,full');

    // Temporary Stock Reservations (101) & Configurable Discounts (102)
    Route::get('/stock-reservations', [ReservationDiscountController::class, 'listReservations']);
    Route::post('/stock-reservations', [ReservationDiscountController::class, 'createReservation']);
    Route::post('/stock-reservations/{id}/release', [ReservationDiscountController::class, 'releaseReservation']);
    Route::post('/stock-reservations/expire-overdue', [ReservationDiscountController::class, 'expireOverdue']);
    Route::get('/discounts', [ReservationDiscountController::class, 'listDiscounts']);
    Route::post('/discounts', [ReservationDiscountController::class, 'createDiscount']);
    Route::post('/discounts/preview', [ReservationDiscountController::class, 'previewDiscount']);

    // Suppliers & Customers (aggregated from PostgreSQL)
    Route::get('/suppliers', [SupplierController::class, 'index'])
        ->middleware('role.module:supplier,view');
    Route::get('/customers', [CustomerController::class, 'index'])
        ->middleware('role.module:pelanggan,view');

    // Super Admin User & Security Management
    Route::get('/users', [UserController::class, 'index'])
        ->middleware('role.module:users,full');
    Route::post('/users', [UserController::class, 'store'])
        ->middleware('role.module:users,full');
    Route::post('/users/{user}/toggle-active', [UserController::class, 'toggleActive'])
        ->middleware('role.module:users,full');
    Route::post('/users/{user}/unlock', [UserController::class, 'unlock'])
        ->middleware('role.module:users,full');
    Route::post('/users/{user}/reset-password', [UserController::class, 'resetPassword'])
        ->middleware('role.module:users,full');

    // Governance, RBAC Hierarchy, Temp Permissions, Role Change Approvals, Access Reviews & Monitoring
    Route::get('/governance/role-hierarchy', [GovernanceController::class, 'roleHierarchy'])
        ->middleware('role.module:users,full');
    Route::post('/governance/temporary-permissions', [GovernanceController::class, 'grantTemporaryPermission'])
        ->middleware('role.module:users,full');
    Route::get('/governance/role-changes', [GovernanceController::class, 'listRoleChangeRequests'])
        ->middleware('role.module:users,full');
    Route::post('/governance/role-changes', [GovernanceController::class, 'requestRoleChange'])
        ->middleware('role.module:users,full');
    Route::post('/governance/role-changes/{id}/review', [GovernanceController::class, 'reviewRoleChange'])
        ->middleware('role.module:users,full');
    Route::match(['get', 'post'], '/governance/access-reviews', [GovernanceController::class, 'accessReviews'])
        ->middleware('role.module:users,full');
    Route::get('/governance/monitoring', [GovernanceController::class, 'systemMonitoring'])
        ->middleware('role.module:users,full');
    Route::post('/governance/email-outbox', [GovernanceController::class, 'queueOutboxEmail'])
        ->middleware('role.module:users,full');
});

// Versioned API v1 alias without breaking existing clients (139)
Route::prefix('v1')->group(function () {
    Route::get('/health', function () {
        return response()->json(['status' => 'ok', 'api_version' => 'v1', 'timestamp_utc' => now('UTC')->toIso8601String()]);
    });
    Route::get('/openapi.json', [OpenApiController::class, 'spec']);
    Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
});
