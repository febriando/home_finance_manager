# FamilyKas (`home_finance_manager`)

Aplikasi manajemen keuangan keluarga berbasis mobile/multi-platform dengan backend REST API Go, sinkronisasi offline-first (SQLite), dan panel administrasi Superadmin berbasis Svelte.

## Struktur Repositori

| Direktori | Deskripsi |
| :--- | :--- |
| `backend/` | REST API server (Go, Gin, GORM, MySQL 8.0) beserta `Dockerfile` dan `docker-compose.yml`. |
| `frontend/` | Aplikasi klien FamilyKas (Flutter, Riverpod, GoRouter, Dio, SQLite offline-first). |
| `web-cms/` | Panel administrasi Superadmin (Svelte 5, Vite 8) untuk statistik, manajemen pengguna, dan konfigurasi SMTP. |
| `mailcow-dockerized/` | Submodule server email self-hosted (Mailcow Dockerized). |
| `myAssets/` | Aset branding dan grafis aplikasi (logo, ikon Play Store, screenshot). |

## Tech Stack

### Backend (`backend/`)
- **Bahasa & Framework**: Go `1.22`, Gin (`v1.10.0`)
- **Database & ORM**: MySQL `8.0`, GORM (`v1.25.10`) dengan `AutoMigrate`
- **Autentikasi & Keamanan**: JWT (`golang-jwt/jwt/v5`), password hashing `bcrypt` (`golang.org/x/crypto`)
- **Konfigurasi**: `godotenv` (`.env` dan environment variables)
- **Email**: SMTP (`net/smtp` dengan SSL/TLS port `465` atau STARTTLS) dengan konfigurasi tersimpan di database

### Frontend (`frontend/`)
- **Framework**: Flutter (Dart SDK `^3.8.1`), Package Android `com.familykas.family_kas` (v`1.0.0+4`)
- **State Management & Routing**: Riverpod (`flutter_riverpod`, `riverpod_annotation`), GoRouter (`go_router`)
- **Networking & Serialization**: Dio (`dio`), Freezed (`freezed_annotation`), `json_annotation`
- **Penyimpanan Lokal & Offline-First**: `sqflite` (`family_kas.db`), `flutter_secure_storage`, `shared_preferences`, `connectivity_plus`
- **Fitur UI & Lainnya**: `fl_chart`, `intl`, `google_sign_in`

### Web CMS (`web-cms/`)
- **Framework & Bundler**: Svelte `5`, Vite `8` (`@sveltejs/vite-plugin-svelte`)

## Fitur Utama

- **Autentikasi & Akun**: Registrasi, login email/password, refresh token JWT, Google Sign-In, verifikasi email via SMTP, manajemen profil, ubah password, dan upload avatar.
- **Pencatatan Keuangan**: CRUD kategori, pemasukan (`incomes`), pengeluaran (`expenses`), anggaran bulanan (`budgets`) beserta perhitungan progres, dan target tabungan (`savings`).
- **Dashboard & Laporan**: Ringkasan saldo, pemasukan/pengeluaran, sisa anggaran, grafik harian/bulanan, statistik pengeluaran, dan laporan (`daily`, `weekly`, `monthly`, `yearly`).
  > **Catatan**: Endpoint `/api/v1/reports/export/pdf` dan `/api/v1/reports/export/excel` saat ini masih berupa mock/placeholder.
- **Offline-First Sync**: `SyncInterceptor` pada Dio menyimpan cache respons API ke SQLite dan mencatat operasi `POST`/`PUT`/`DELETE` offline ke tabel `sync_queue` dengan ID sementara negatif (`generateTempId`). Saat koneksi kembali tersedia, antrean dikirim ke server dan referensi foreign key (`category_id`) diperbarui otomatis.
- **Panel Superadmin (`web-cms`)**: Ringkasan jumlah pengguna, kategori, dan transaksi; daftar pengguna serta perubahan role (`user` / `superadmin`); dan konfigurasi server SMTP.
- **Kebijakan Privasi**: Halaman HTML statis tersedia di `GET /privacy`.

## Persyaratan

- Go `1.22+` (atau Docker & Docker Compose)
- MySQL `8.0`
- Flutter SDK (kompatibel Dart `^3.8.1`)
- Node.js & npm (untuk `web-cms`)

## Memulai

### 1. Backend (`backend/`)

#### Menggunakan Docker Compose
```powershell
cd backend
docker compose up --build -d
```
Konfigurasi default `backend/docker-compose.yml`:
- API: `http://localhost:8080`
- MySQL: host port `3307` -> container port `3306` (database `family_kas`, user `family_kas_user`)

#### Menjalankan Secara Lokal
1. Salin `backend/.env.example` menjadi `backend/.env` dan sesuaikan nilainya:
   ```env
   PORT=8080
   APP_URL=http://localhost:8080
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=your_secure_password_here
   DB_NAME=family_kas
   JWT_SECRET=generate_a_random_jwt_secret_here
   JWT_REFRESH_SECRET=generate_a_random_refresh_secret_here
   JWT_EXPIRATION_MINUTES=60
   JWT_REFRESH_EXPIRATION_DAYS=7
   ```
   `APP_URL` bersifat opsional (default `http://localhost:8080`) dan digunakan untuk membentuk tautan verifikasi email.
2. Jalankan server:
   ```powershell
   cd backend
   go mod download
   go run main.go
   ```
   Migrasi tabel (`users`, `categories`, `incomes`, `expenses`, `budgets`, `savings`, `notifications`, `smtp_settings`) berjalan otomatis saat server start, dan direktori `storage/uploads` dibuat otomatis.

### 2. Frontend (`frontend/`)

1. Instal dependensi:
   ```powershell
   cd frontend
   flutter pub get
   ```
2. Jika mengubah model Freezed/Riverpod, jalankan code generator:
   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Jalankan aplikasi dengan menentukan host API:
   ```powershell
   flutter run --dart-define=API_HOST=http://10.0.2.2:8080
   ```
   Catatan `ApiEndpoints.host`:
   - Gunakan `http://10.0.2.2:8080` untuk Android Emulator atau IP lokal komputer untuk perangkat fisik.
   - Jika `API_HOST` tidak diset, mode debug mengarah ke `http://192.168.10.116:8080` dan mode release mengarah ke `https://familykas.fmanik.com`.
4. Build Android Release (APK / App Bundle):
   ```powershell
   flutter build appbundle --release
   ```
   Konfigurasi signing release dibaca dari `frontend/android/key.properties` bila tersedia.

### 3. Web CMS (`web-cms/`)

1. Salin `web-cms/.env.example` menjadi `web-cms/.env`:
   ```env
   VITE_API_BASE=http://localhost:8080/api/v1
   ```
2. Instal dependensi dan jalankan server pengembangan:
   ```powershell
   cd web-cms
   npm install
   npm run dev
   ```
3. Build produksi:
   ```powershell
   npm run build
   ```
   Login pada CMS hanya mengizinkan akun dengan role `superadmin`.

## Referensi API

Base URL: `/api/v1`

### Publik & Autentikasi
| Method | Endpoint | Keterangan |
| :--- | :--- | :--- |
| `GET` | `/privacy` | Halaman Kebijakan Privasi (di luar prefix `/api/v1`). |
| `GET` | `/uploads/*` | File statis hasil upload (di luar prefix `/api/v1`). |
| `POST` | `/api/v1/auth/register` | Registrasi pengguna baru. |
| `POST` | `/api/v1/auth/login` | Login email & password. |
| `POST` | `/api/v1/auth/refresh` | Perbarui access token menggunakan refresh token. |
| `POST` | `/api/v1/auth/google` | Login dengan Google Sign-In. |
| `GET` | `/api/v1/auth/verify-email` | Verifikasi email melalui token. |

### Protected (Memerlukan `Authorization: Bearer <token>`)
| Modul | Endpoint | Method |
| :--- | :--- | :--- |
| **Profil** | `/profile`, `/profile/password`, `/profile/avatar`, `/auth/resend-verification` | `GET`, `PUT`, `POST` |
| **Dashboard & Laporan** | `/dashboard`, `/reports`, `/reports/export/pdf`, `/reports/export/excel` | `GET` |
| **Kategori** | `/categories`, `/categories/:id` | `POST`, `GET`, `PUT`, `DELETE` |
| **Pemasukan** | `/incomes`, `/incomes/:id` | `POST`, `GET`, `PUT`, `DELETE` |
| **Pengeluaran** | `/expenses`, `/expenses/:id` | `POST`, `GET`, `PUT`, `DELETE` |
| **Anggaran** | `/budgets`, `/budgets/:id`, `/budgets/progress` | `POST`, `GET`, `PUT`, `DELETE` |
| **Tabungan** | `/savings`, `/savings/:id` | `POST`, `GET`, `PUT`, `DELETE` |

### Superadmin (Memerlukan role `superadmin`)
| Method | Endpoint | Keterangan |
| :--- | :--- | :--- |
| `GET` | `/api/v1/admin/stats` | Statistik pengguna, kategori, dan total transaksi. |
| `GET` | `/api/v1/admin/users` | Daftar seluruh pengguna. |
| `POST` | `/api/v1/admin/users/:id/role` | Mengubah role pengguna. |
| `GET` | `/api/v1/admin/smtp` | Membaca konfigurasi SMTP. |
| `POST` | `/api/v1/admin/smtp` | Menyimpan konfigurasi SMTP. |

## Catatan Deployment & Keamanan

- Ganti nilai `JWT_SECRET`, `JWT_REFRESH_SECRET`, dan kredensial database default pada `backend/docker-compose.yml` serta `backend/.env` sebelum deployment produksi.
- Pastikan konfigurasi SMTP sudah disimpan melalui panel `web-cms` agar pengiriman email verifikasi berjalan.
- `backend/internal/service/mail_service.go` saat ini menggunakan `InsecureSkipVerify: true` pada koneksi TLS SMTP; pertimbangkan mengaktifkan verifikasi sertifikat pada lingkungan produksi.
- `backend/Dockerfile` menyalin `.env` secara langsung ke dalam image; pastikan file sensitif tidak ikut ter-commit atau gunakan injeksi environment variable dari orchestrator.

## Kontak

Untuk permintaan penghapusan akun atau pertanyaan kebijakan privasi sesuai halaman `/privacy`, hubungi `admin@fmanik.com`.
