# StockFlow Enterprise — Sistem Distribusi & Manajemen Persediaan

Aplikasi web kelas enterprise untuk manajemen distribusi dan persediaan multi-gudang (**PT Nusantara Niaga Distribusi**), dibangun menggunakan **React + TypeScript + Tailwind CSS (Vite)** pada sisi frontend, **Laravel 12 + Sanctum** pada sisi backend API, dan **PostgreSQL 17** sebagai basis data utama.

---

## 1. Pemenuhan 6 Kriteria Web Kelas Enterprise

1. **Banyak Peran Pengguna dengan Hak Berbeda (Server-Side RBAC)**
   - Matriks otorisasi 6 peran × modul ditegakkan di backend ([`RbacMatrix.php`](backend/app/Support/RbacMatrix.php) & middleware [`RequireModuleAccess.php`](backend/app/Http/Middleware/RequireModuleAccess.php)), serta disinkronkan di UI sehingga tiap peran hanya melihat halaman yang sesuai jobdesknya.
2. **Keamanan Berlapis**
   - Autentikasi token **Laravel Sanctum** dengan password ter-hash `bcrypt`, *rate limiting* login (`throttle:10,1`), **account lockout** otomatis 15 menit setelah 5x salah kata sandi, serta HTTP security headers ([`SecurityHeaders.php`](backend/app/Http/Middleware/SecurityHeaders.php)).
3. **Jejak Audit Anti-Manipulasi (*Hash-Chained Audit Trail*)**
   - Tabel `audit_logs` dilindungi **PostgreSQL trigger** (`trg_audit_logs_immutable`) yang menolak `UPDATE` dan `DELETE` langsung di level database.
   - Setiap catatan dirangkai menggunakan **HMAC-SHA256 Hash Chain** (`prev_hash` + `record_hash`) di [`AuditLogger.php`](backend/app/Services/AuditLogger.php) dengan endpoint verifikasi integritas `GET /api/audit-logs/verify`.
4. **Proses Bisnis dengan Persetujuan (*Maker-Checker*)**
   - Alur pengajuan *Purchase Order (PO)*, *Transfer Gudang*, dan *Retur Barang* (`draft → pending_approval → approved / rejected`) di [`ApprovalController.php`](backend/app/Http/Controllers/Api/ApprovalController.php) dengan aturan ketat: pembuat pengajuan tidak dapat menyetujui pengajuannya sendiri (`422`).
5. **Data Besar yang Tetap Cepat**
   - Indeks komposit PostgreSQL, *server-side pagination* (`per_page` hingga 100 baris), query terfilter di database, serta caching agregasi dashboard (`Cache::remember`).
6. **Rencana Pemulihan Bencana (*Disaster Recovery*)**
   - Snapshot database PostgreSQL via `pg_dump` terverifikasi checksum **SHA-256** ([`BackupService.php`](backend/app/Services/BackupService.php) & perintah `php artisan stockflow:backup`), *soft-delete & restore* data produk, serta panduan lengkap RTO/RPO di [`DISASTER_RECOVERY.md`](DISASTER_RECOVERY.md).

---

## 2. Daftar 6 Akun Demo (Kata Sandi: `Password123`)

| Peran | Email | Fokus Utama |
| :--- | :--- | :--- |
| **Super Admin** | `admin@stockflow.id` | Dashboard Sistem, Kelola Pengguna (tambah/nonaktif/unlock/reset password), Audit Trail, Backup & DR |
| **Owner / Director** | `direktur@stockflow.id` | Dashboard Analitik, Persetujuan Bisnis (Approver), Pembayaran (*view*), Laporan Eksekutif (CSV) |
| **Admin Gudang** | `gudang@stockflow.id` | Dashboard Operasional Gudang, Data Produk, Penerimaan & Pengiriman (*Inbound/Outbound*), Stock Opname, Transfer & Retur |
| **Purchasing** | `purchasing@stockflow.id` | Dashboard Pengadaan, Data Produk, Data Supplier, Purchase Order (PO), Tagihan Supplier (AP) |
| **Sales** | `sales@stockflow.id` | Dashboard Penjualan, Data Produk (*view*), Data Pelanggan, Retur Pelanggan, Piutang Pelanggan (AR) |
| **Finance** | `finance@stockflow.id` | Dashboard Keuangan, Pembayaran (cicilan parsial & pelunasan AR/AP + CSV), Persetujuan Retur, Laporan Keuangan, Audit Trail |

---

## 3. Cara Menjalankan Aplikasi

### Prasyarat
- **PHP 8.2+** (ekstensi `pdo_pgsql` dan `pgsql` aktif) & **Composer**
- **PostgreSQL 17** (database `stockflow` berjalan di `127.0.0.1:5432`)
- **Node.js 18+** & **npm**

### Langkah Menjalankan
1. **Terminal 1 — Jalankan Backend Laravel API:**
   ```powershell
   cd c:\xampp\htdocs\stockflow-web\backend
   php artisan serve --port=8000
   ```
2. **Terminal 2 — Jalankan Frontend Vite:**
   ```powershell
   cd c:\xampp\htdocs\stockflow-web
   npm run dev
   ```
3. Buka browser ke **`http://localhost:3000`** dan masuk menggunakan salah satu akun pada tabel di atas.

---

## 4. Pengujian Otomatis

- **Backend Feature Tests (PostgreSQL `stockflow_test`):**
  ```powershell
  cd c:\xampp\htdocs\stockflow-web\backend
  php artisan test --filter=EnterpriseCriteriaTest
  ```
- **Frontend TypeScript & Build Check:**
  ```powershell
  cd c:\xampp\htdocs\stockflow-web
  npm run lint
  npm run build
  ```
