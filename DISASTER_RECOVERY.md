# Rencana Pemulihan Bencana (Disaster Recovery Plan) — StockFlow Enterprise

Dokumen ini mendefinisikan prosedur pemulihan bencana (*Disaster Recovery*) untuk aplikasi **StockFlow** (`PT Nusantara Niaga Distribusi`) berbasis **Laravel API + PostgreSQL 17**.

## 1. Target Pemulihan (RTO & RPO)
- **RPO (Recovery Point Objective):** Maksimal **1 jam** (backup otomatis terjadwal per jam via `php artisan stockflow:backup` + arsip harian).
- **RTO (Recovery Time Objective):** Maksimal **30 menit** untuk pemulihan penuh database PostgreSQL dan layanan API.

## 2. Mekanisme Backup Terverifikasi
- Seluruh snapshot database dibuat menggunakan `pg_dump` dalam format SQL bersih (`--clean --if-exists`) ke direktori `backend/storage/app/backups/`.
- Setiap file backup disertai file checksum `.sha256` untuk mendeteksi korupsi file sebelum proses restore.
- Pembuatan dan pengunduhan backup hanya diizinkan untuk peran **Super Admin** dan tercatat otomatis ke `audit_logs` (`backup.created`).

### Perintah Backup Manual / Terjadwal
```powershell
cd c:\xampp\htdocs\stockflow-web\backend
php artisan stockflow:backup
```

## 3. Pemulihan Data Operasional (Soft Delete)
- Penghapusan data produk dan pengajuan menggunakan **Soft Delete** (`deleted_at`) sehingga penghapusan tidak disengaja dapat langsung dipulihkan melalui endpoint `POST /api/products/{id}/restore` tanpa perlu restore seluruh database.

## 4. Prosedur Restore Saat Bencana
1. Verifikasi integritas checksum backup melalui API `POST /api/backups/{filename}/verify` atau bandingkan hash SHA-256 file `.sql` dengan `.sql.sha256`.
2. Hentikan sementara traffic tulis ke API (`php artisan down`).
3. Jalankan restore ke PostgreSQL:
   ```powershell
   & "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -h 127.0.0.1 -d stockflow -v ON_ERROR_STOP=1 -f backend\storage\app\backups\<nama_file>.sql
   ```
4. Verifikasi keutuhan rantai jejak audit melalui `GET /api/audit-logs/verify`.
5. Aktifkan kembali API (`php artisan up`).
