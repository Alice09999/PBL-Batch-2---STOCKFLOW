# Panduan Pengguna StockFlow Enterprise (Per 6 Peran)

## 1. Super Admin (`admin@stockflow.id`)
- Mengelola akun pengguna (`Kelola Pengguna`): tambah user, aktif/nonaktif akun, buka kunci lockout, dan reset kata sandi.
- Memantau `Audit Trail` HMAC-SHA256 & memverifikasi keutuhan rantai hash.
- Menjalankan snapshot `Backup & DR` PostgreSQL (`pg_dump`) dan mengunduh file cadangan.

## 2. Owner / Director (`direktur@stockflow.id`)
- Memantau Dashboard Eksekutif (valuasi aset, tren penjualan vs pembelian, utilisasi 4 gudang).
- Menyetujui/menolak seluruh pengajuan PO, Transfer, dan Retur (Maker-Checker).
- Mengakses `Laporan Eksekutif`, menyimpan filter favorit, mencetak laporan, dan menutup periode akuntansi.

## 3. Admin Gudang (`gudang@stockflow.id`)
- Mengelola katalog `Data Produk`, pemulihan arsip *soft-delete*, serta `Impor Massal CSV`.
- Mencatat `Penerimaan & Pengiriman` (Inbound/Outbound) dan `Stock Opname`.
- Mengajukan/menyetujui Transfer antar gudang serta berdiskusi lewat kolom komentar dokumen.

## 4. Purchasing (`purchasing@stockflow.id`)
- Memantau prioritas restock, `Data Supplier`, dan mengajukan `Purchase Order (PO)` lengkap dengan lampiran dokumen.
- Memantau tagihan hutang supplier (AP).

## 5. Sales (`sales@stockflow.id`)
- Memantau `Data Pelanggan`, `Data Produk`, dan mengajukan Retur penjualan.
- Memantau piutang pelanggan (AR).

## 6. Finance / Kasir (`finance@stockflow.id`)
- Mengelola `Pembayaran Faktur` (AR/AP), pelunasan parsial/penuh, dan ekspor CSV.
- Menutup/membuka periode akuntansi bulanan dan menyetujui dokumen Retur.
- Mengakses `Laporan Eksekutif` dan `Audit Trail`.
