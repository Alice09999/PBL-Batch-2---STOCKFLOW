# Skenario Demonstrasi Akhir StockFlow Enterprise

1. **Keamanan Login & 2FA Opsional**:
   - Login cepat sebagai `Super Admin` (`Password123`), tunjukkan menu **Keamanan Akun** (Ganti Password, API Key Pribadi, 2FA OTP Opsional, Unduh Data Pribadi JSON, Keluar Semua Perangkat).
   - Uji lockout otomatis setelah 5x salah password lalu buka kunci dari `Kelola Pengguna`.
2. **Operasional & Maker-Checker**:
   - Login sebagai `Purchasing`, buat pengajuan PO baru + unggah lampiran PDF/gambar + tulis komentar dokumen.
   - Tunjukkan bahwa `Purchasing` tidak bisa menyetujui PO buatannya sendiri (Maker-Checker).
   - Login sebagai `Owner`, setujui PO tersebut (otomatis mencatat audit & antrean webhook lokal).
3. **Logika PostgreSQL & Kinerja**:
   - Tunjukkan `Data Produk` dengan pencarian teks penuh (`tsvector`), *soft-delete* + *restore*, serta `Impor Massal CSV`.
   - Jalankan `php artisan stockflow:rekap-harian` (Stored Procedure `CURSOR`) dan `php artisan test --filter=EnterpriseCriteriaTest` untuk membuktikan seluruh logika PL/pgSQL & keamanan lulus.
4. **Audit Trail & Disaster Recovery**:
   - Buka `Audit Trail` dan klik **Verifikasi Rantai Hash** (HMAC-SHA256 + trigger `trg_audit_logs_immutable`).
   - Buka `Backup & DR`, buat snapshot `pg_dump`, dan verifikasi checksum SHA-256.
5. **Asisten AI Gemini**:
   - Buka widget **Asisten AI StockFlow** dan ajukan pertanyaan stok menipis atau antrean persetujuan sesuai hak akses peran.
