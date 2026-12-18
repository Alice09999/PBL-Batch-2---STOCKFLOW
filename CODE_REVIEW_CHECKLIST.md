# Checklist Tinjauan Kode Silang (Code Review Checklist)

- [x] Autentikasi & Keamanan: Bcrypt hashing, Sanctum Bearer token, lockout 5x gagal, kebijakan password, Magic Link, Trusted Devices, 2FA OTP opsional.
- [x] RBAC 6 Peran: Middleware `RequireModuleAccess`, `RbacMatrix`, pemisahan tugas Maker-Checker, hak sementara, dan persetujuan perubahan peran.
- [x] Integritas PostgreSQL: Foreign keys, CHECK constraints, trigger audit tingkat baris, trigger immutability `audit_logs`, rantai hash HMAC-SHA256, stored function & procedure (OUT, CURSOR), SAVEPOINT, dan partisi tabel.
- [x] Pengujian Otomatis: Seluruh endpoint dan logika PostgreSQL diuji melalui `php artisan test --filter=EnterpriseCriteriaTest` dan `npm run lint && npm run build`.
- [x] Rahasia di Luar Kode: `.env` & kunci API Gemini dikecualikan melalui `.gitignore`.
