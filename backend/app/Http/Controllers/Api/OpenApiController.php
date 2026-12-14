<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;

class OpenApiController extends Controller
{
    public function spec(): JsonResponse
    {
        return response()->json([
            'openapi' => '3.0.3',
            'info' => [
                'title' => 'StockFlow Enterprise API',
                'version' => '1.0.0',
                'description' => 'REST API Laravel 12 + PostgreSQL 17 untuk sistem distribusi multi-peran StockFlow.',
            ],
            'paths' => [
                '/api/auth/login' => ['post' => ['summary' => 'Login dengan email & password (Sanctum + Lockout)']],
                '/api/auth/forgot-password' => ['post' => ['summary' => 'Buat token reset password sekali pakai (15 menit)']],
                '/api/auth/reset-password' => ['post' => ['summary' => 'Reset password menggunakan token sekali pakai']],
                '/api/auth/login-history' => ['get' => ['summary' => 'Riwayat percobaan login pribadi pengguna']],
                '/api/dashboard/summary' => ['get' => ['summary' => 'Ringkasan KPI ter-cache per gudang']],
                '/api/notifications' => ['get' => ['summary' => 'Notifikasi operasional sesuai peran']],
                '/api/products' => ['get' => ['summary' => 'Katalog produk terpaginasi'], 'post' => ['summary' => 'Tambah produk baru']],
                '/api/stock-movements' => ['get' => ['summary' => 'Riwayat Inbound/Outbound/Opname'], 'post' => ['summary' => 'Catat mutasi stok atomik']],
                '/api/approvals' => ['get' => ['summary' => 'Daftar pengajuan Maker-Checker'], 'post' => ['summary' => 'Buat pengajuan baru']],
                '/api/payments' => ['get' => ['summary' => 'Daftar faktur AR/AP']],
                '/api/reports/executive' => ['get' => ['summary' => 'Laporan valuasi eksekutif']],
                '/api/audit-logs' => ['get' => ['summary' => 'Daftar jejak audit immutable']],
                '/api/audit-logs/verify' => ['get' => ['summary' => 'Verifikasi keutuhan rantai HMAC-SHA256']],
                '/api/backups' => ['get' => ['summary' => 'Daftar snapshot pg_dump'], 'post' => ['summary' => 'Buat snapshot backup baru']],
                '/api/users' => ['get' => ['summary' => 'Daftar akun RBAC'], 'post' => ['summary' => 'Buat akun pengguna baru']],
            ],
        ]);
    }
}
