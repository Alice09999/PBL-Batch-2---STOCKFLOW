<?php

namespace Database\Seeders;

use App\Models\ApprovalRequest;
use App\Models\Payment;
use App\Models\Product;
use App\Models\User;
use App\Models\Warehouse;
use App\Services\AuditLogger;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class EnterpriseSeeder extends Seeder
{
    public function run(): void
    {
        $password = Hash::make('Password123');

        $accounts = [
            [
                'name' => 'Raka Pratama',
                'email' => 'admin@stockflow.id',
                'role' => 'super_admin',
                'role_label' => 'Super Admin',
                'department' => 'Sistem & Operasional TI',
                'initials' => 'RP',
            ],
            [
                'name' => 'Hendra Wijaya',
                'email' => 'direktur@stockflow.id',
                'role' => 'owner',
                'role_label' => 'Owner / Director',
                'department' => 'Direksi Eksekutif',
                'initials' => 'HW',
            ],
            [
                'name' => 'Budi Santoso',
                'email' => 'gudang@stockflow.id',
                'role' => 'admin_gudang',
                'role_label' => 'Admin Gudang',
                'department' => 'Logistik & Pergudangan',
                'initials' => 'BS',
            ],
            [
                'name' => 'Siti Rahmawati',
                'email' => 'purchasing@stockflow.id',
                'role' => 'purchasing',
                'role_label' => 'Purchasing',
                'department' => 'Pengadaan & Relasi Supplier',
                'initials' => 'SR',
            ],
            [
                'name' => 'Dimas Kusuma',
                'email' => 'sales@stockflow.id',
                'role' => 'sales',
                'role_label' => 'Sales',
                'department' => 'Penjualan Grosir & B2B',
                'initials' => 'DK',
            ],
            [
                'name' => 'Ratna Dewi',
                'email' => 'finance@stockflow.id',
                'role' => 'finance',
                'role_label' => 'Finance',
                'department' => 'Keuangan & Akuntansi',
                'initials' => 'RD',
            ],
        ];

        $usersByRole = [];
        foreach ($accounts as $acc) {
            $usersByRole[$acc['role']] = User::updateOrCreate(
                ['email' => $acc['email']],
                array_merge($acc, ['password' => $password, 'is_active' => true])
            );
        }

        $warehouses = [
            ['id' => 'cikarang', 'name' => 'Gudang Pusat Cikarang', 'city' => 'Bekasi', 'capacity_units' => 60000],
            ['id' => 'surabaya', 'name' => 'Gudang Regional Surabaya', 'city' => 'Surabaya', 'capacity_units' => 45000],
            ['id' => 'bandung', 'name' => 'Gudang Cabang Bandung', 'city' => 'Bandung', 'capacity_units' => 30000],
            ['id' => 'medan', 'name' => 'Gudang Cabang Medan', 'city' => 'Medan', 'capacity_units' => 25000],
        ];

        foreach ($warehouses as $wh) {
            Warehouse::updateOrCreate(['id' => $wh['id']], $wh);
        }

        if (Product::count() === 0) {
            $categories = [
                'Sembako & Bahan Pokok',
                'Minuman Kemasan',
                'Makanan Ringan',
                'Perawatan Rumah Tangga',
                'Produk Susu & Nutrisi',
                'Bumbu & Saus',
            ];
            $suppliers = [
                'PT Indofood Sukses Makmur',
                'PT Unilever Indonesia Tbk',
                'PT Mayora Indah Tbk',
                'PT Wings Surya',
                'PT Sarihusada Generasi Mahardhika',
            ];
            $warehouseIds = ['cikarang', 'surabaya', 'bandung', 'medan'];

            for ($i = 1; $i <= 120; $i++) {
                $wh = $warehouseIds[($i - 1) % count($warehouseIds)];
                $cat = $categories[($i - 1) % count($categories)];
                $sup = $suppliers[($i - 1) % count($suppliers)];
                $minStock = 25 + (($i * 5) % 40);
                $stockQty = ($i % 7 === 0) ? max(4, $minStock - 15) : ($minStock + 30 + (($i * 17) % 240));

                Product::create([
                    'sku' => sprintf('SKU-%04d', $i),
                    'name' => sprintf('%s Varian %03d', $cat, $i),
                    'category' => $cat,
                    'warehouse_id' => $wh,
                    'stock_qty' => $stockQty,
                    'min_stock' => $minStock,
                    'unit' => ($i % 3 === 0) ? 'Sak' : 'Karton',
                    'unit_price' => 85000 + (($i * 12500) % 450000),
                    'supplier_name' => $sup,
                ]);
            }
        }

        if (ApprovalRequest::count() === 0) {
            $purchasing = $usersByRole['purchasing'];
            $gudang = $usersByRole['admin_gudang'];
            $sales = $usersByRole['sales'];
            $owner = $usersByRole['owner'];
            $superAdmin = $usersByRole['super_admin'];

            $samples = [
                ['PO-202612-001', 'po', 'Restock Beras Premium & Minyak Goreng Q4', 'PT Indofood Sukses Makmur', 'cikarang', 148500000, 650, 'pending_approval', $purchasing->id, null],
                ['PO-202612-002', 'po', 'Pengadaan Susu UHT & Nutrisi Balita', 'PT Sarihusada Generasi Mahardhika', 'surabaya', 92400000, 420, 'pending_approval', $purchasing->id, null],
                ['TRF-202612-003', 'transfer', 'Relokasi Stok Minuman Kemasan ke Bandung', 'Hub Cikarang -> Bandung', 'bandung', 34200000, 280, 'pending_approval', $gudang->id, null],
                ['RET-202612-004', 'retur', 'Retur Kemasan Rusak Pengiriman Medan', 'Toko Makmur Jaya Medan', 'medan', 8750000, 45, 'pending_approval', $sales->id, null],
                ['PO-202612-005', 'po', 'Pengadaan Deterjen & Pembersih Lantai', 'PT Wings Surya', 'cikarang', 67300000, 510, 'approved', $purchasing->id, $owner->id],
                ['TRF-202612-006', 'transfer', 'Penyeimbangan Stok Biskuit Kaleng Surabaya', 'Hub Cikarang -> Surabaya', 'surabaya', 41800000, 310, 'approved', $gudang->id, $superAdmin->id],
                ['PO-202612-007', 'po', 'Draft Pengadaan Saus & Kecap Manis', 'PT Unilever Indonesia Tbk', 'bandung', 28900000, 190, 'draft', $purchasing->id, null],
                ['RET-202612-008', 'retur', 'Klaim Retur Kedaluwarsa Batch B2', 'Minimarket Sejahtera', 'surabaya', 5400000, 30, 'rejected', $sales->id, $owner->id],
                ['RET-202612-009', 'retur', 'Klaim Retur Produk Susu Kemasan Penyok', 'Toko Grosir Sumber Rejeki', 'cikarang', 6250000, 35, 'pending_approval', $sales->id, null],
            ];

            foreach ($samples as [$code, $type, $title, $partner, $wh, $amount, $units, $status, $reqBy, $appBy]) {
                ApprovalRequest::create([
                    'code' => $code,
                    'type' => $type,
                    'title' => $title,
                    'partner_name' => $partner,
                    'warehouse_id' => $wh,
                    'amount' => $amount,
                    'units' => $units,
                    'status' => $status,
                    'requested_by' => $reqBy,
                    'submitted_at' => $status === 'draft' ? null : now()->subHours(rand(2, 48)),
                    'approved_by' => $appBy,
                    'reviewed_at' => $appBy ? now()->subHours(1) : null,
                    'review_note' => $status === 'rejected' ? 'Bukti foto batch belum lengkap.' : ($appBy ? 'Disetujui sesuai anggaran.' : null),
                ]);
            }
        }

        if (Payment::count() === 0) {
            $invoices = [
                ['INV-AR-2026-101', 'receivable', 'Toko Grosir Sumber Rejeki', 'cikarang', 124500000, 40000000, now()->addDays(10), 'partial', 'Transfer BCA'],
                ['INV-AR-2026-102', 'receivable', 'Minimarket Sejahtera Surabaya', 'surabaya', 86200000, 0, now()->subDays(4), 'overdue', null],
                ['INV-AR-2026-103', 'receivable', 'Koperasi Niaga Bandung', 'bandung', 54000000, 54000000, now()->subDays(2), 'paid', 'Virtual Account Mandiri'],
                ['INV-AR-2026-104', 'receivable', 'Toko Makmur Jaya Medan', 'medan', 63800000, 0, now()->addDays(14), 'unpaid', null],
                ['INV-AP-2026-201', 'payable', 'PT Indofood Sukses Makmur', 'cikarang', 148500000, 0, now()->addDays(7), 'unpaid', null],
                ['INV-AP-2026-202', 'payable', 'PT Unilever Indonesia Tbk', 'cikarang', 91000000, 91000000, now()->subDays(5), 'paid', 'RTGS Bank Mandiri'],
                ['INV-AP-2026-203', 'payable', 'PT Sarihusada Generasi Mahardhika', 'surabaya', 72400000, 0, now()->subDays(2), 'overdue', null],
                ['INV-AP-2026-204', 'payable', 'PT Wings Surya', 'bandung', 49500000, 20000000, now()->addDays(12), 'partial', 'Transfer BNI'],
            ];

            foreach ($invoices as [$inv, $dir, $party, $wh, $total, $paid, $due, $status, $method]) {
                Payment::create([
                    'invoice_no' => $inv,
                    'direction' => $dir,
                    'party_name' => $party,
                    'warehouse_id' => $wh,
                    'total_amount' => $total,
                    'paid_amount' => $paid,
                    'due_date' => $due->format('Y-m-d'),
                    'status' => $status,
                    'payment_method' => $method,
                    'paid_at' => $status === 'paid' ? now()->subDays(1) : null,
                ]);
            }
        }

        if (\App\Models\AuditLog::count() === 0) {
            AuditLogger::record(
                'system.seeded',
                'audit',
                $usersByRole['super_admin'],
                'System',
                'stockflow-enterprise',
                ['warehouses' => 4, 'products' => Product::count(), 'approvals' => ApprovalRequest::count()]
            );
        }
    }
}
