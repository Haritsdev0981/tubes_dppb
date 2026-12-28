# TELOVED — Campus-Based Preloved Marketplace

> *"Barang lama, rasa baru."*

**TELOVED** adalah aplikasi mobile **Campus-Based Preloved Marketplace** berbasis **Flutter** untuk Tugas Besar mata kuliah **Desain dan Pemrograman Perangkat Bergerak (DPPB)**. Aplikasi ini menghubungkan mahasiswa di lingkungan kampus untuk jual-beli barang preloved secara terstruktur melalui **3 sudut pandang (3 POV)**:

1. **Buyer (Pembeli):** Menjelajahi katalog produk, mencari/memfilter barang, mengelola wishlist, melakukan checkout, pembayaran, konfirmasi pesanan selesai, serta memberi rating & ulasan.
2. **Seller (Penjual):** Mengunggah dan mengelola produk beserta galeri fotonya, memantau pesanan masuk, serta memperbarui status pengiriman dan pembayaran.
3. **Admin:** Mengelola kategori produk, memoderasi produk (Approve/Reject), serta mengelola pengguna dan verifikasi akun mahasiswa.

---

## Anggota Tim & Peran

| Nama | NIM | GitHub | Peran |
| :--- | :--- | :--- | :--- |
| **Harits** | `607012500069` | [@Haritsdev0981](https://github.com/Haritsdev0981) | Lead, Core/Catalog/Products, Reviewer & Merger |
| **Aurellia Novitri Putri Riyanto (Aurel)** | `607012500034` | [@aureelnp](https://github.com/aureelnp) | Auth Multi-Role, Users, Wishlists & Reviews |
| **Alfarezi Basir (Ares)** | `607012500036` | [@alfarezi170107-ux](https://github.com/alfarezi170107-ux) | Orders, Order Details, Payments & E2E Testing |

---

## Pembagian Tugas & 9 Resource CRUD

Setiap anggota bertanggung jawab atas **3 resource CRUD penuh** (`GET`, `POST`, `PUT`/`PATCH`, `DELETE`) yang terhubung ke REST API:

| Anggota | Resource CRUD | Endpoint | Fitur Utama |
| :--- | :--- | :--- | :--- |
| **Harits** | `products` | `/products` | Katalog Buyer (`GridView`), Kelola Produk Seller, Moderasi Admin |
| **Harits** | `categories` | `/categories` | Manajemen Kategori (Admin) & Filter Kategori |
| **Harits** | `product_images` | `/product-images` | Galeri Foto Produk (Seller) & Slider Foto Detail Produk (Buyer) |
| **Aurel** | `users` | `/users` | Profil & Edit Profil 3 Role, Pengajuan Verifikasi, Manajemen Pengguna (Admin) |
| **Aurel** | `wishlists` | `/wishlists` | Daftar Wishlist Buyer (`ListView`) & Toggle Wishlist |
| **Aurel** | `reviews` | `/reviews` | Rating 1–5 & Ulasan Buyer (`Completed`), Ulasan Produk/Seller |
| **Ares** | `orders` | `/orders` | Riwayat Pesanan Buyer, Pesanan Masuk Seller, Update Status |
| **Ares** | `order_details` | `/order-details` | Halaman Checkout, Validasi Stok, Rincian Item Pesanan |
| **Ares** | `payments` | `/payments` | Pembayaran (Transfer/QRIS/E-Wallet), Cek Status & Retry |

---

## Struktur Folder Modular (`lib/`)

```text
lib/
├── main.dart                  # Entry point (runApp, MaterialApp, tema, routes)
├── models/                    # Class model data (fromJson / toJson)
├── services/                  # HTTP client (ApiClient, TokenStorage) & service API
├── screens/                   # Halaman UI per POV / fitur
│   ├── auth/                  # Splash, Welcome, Login, Register
│   ├── buyer/                 # Fitur & shell navigasi Buyer
│   ├── seller/                # Fitur & shell navigasi Seller
│   └── admin/                 # Fitur & shell navigasi Admin
├── widgets/                   # Komponen UI reusable
└── utils/                     # Konstanta config API, routes, formatter, tema
```

---

## URL REST API Publik

- **Status Saat Ini:** *Placeholder (dalam tahap development lokal)*
- **URL API Publik (Produksi):** `https://<domain-api-publik-kelompok>/api` *(akan diisi setelah backend selesai di-hosting)*
- **Default Development Lokal (`lib/utils/api_config.dart`):**
  - Android Emulator: `http://10.0.2.2:8000/api`
  - iOS Simulator / Web / Desktop: `http://127.0.0.1:8000/api`

Base URL dapat dioverride saat menjalankan aplikasi menggunakan flag `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=https://api.domain-kelompok.com/api
```

---

## Akun Uji (3 Role)

> **Catatan:** Kredensial akun uji akan dilengkapi pada tahap integrasi Auth & Release (M2/M4).

| Role | Email / Username | Password | Keterangan |
| :--- | :--- | :--- | :--- |
| **Buyer** | `buyer@teloved.test` *(placeholder)* | `********` | Akses katalog, wishlist, checkout, review |
| **Seller** | `seller@teloved.test` *(placeholder)* | `********` | Akses kelola produk, galeri foto, pesanan masuk |
| **Admin** | `admin@teloved.test` *(placeholder)* | `********` | Akses moderasi produk, kategori, manajemen user |

---

## Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK `>=3.47.0` / Dart SDK `^3.14.2` (lihat `pubspec.yaml` & `pubspec.lock`)
- Emulator Android / iOS Simulator / Perangkat fisik / Chrome (Web)

### Langkah Menjalankan
```bash
# 1. Clone repository
git clone https://github.com/Haritsdev0981/tubes_dppb.git
cd tubes_dppb

# 2. Unduh dependencies
flutter pub get

# 3. Jalankan aplikasi (default local dev API)
flutter run

# Atau arahkan ke URL REST API publik
flutter run --dart-define=API_BASE_URL=https://api.domain-kelompok.com/api
```

### Pemeriksaan Kode & Pengujian
```bash
flutter analyze
flutter test
```

---

## Panduan Git Flow Tim

Seluruh anggota tim wajib mengikuti alur kerja kolaborasi yang juga dirinci di [PANDUAN_PENGERJAAN.md](PANDUAN_PENGERJAAN.md):

1. **Selalu mulai dari `main` terbaru:**
   ```bash
   git checkout main
   git pull origin main
   ```
2. **Buat branch sesuai konvensi:**
   - Fitur: `feat/<nama-fitur>-<nama-anggota>`
   - Bugfix: `fix/<nama-bug>-<nama-anggota>`
   - Dokumentasi / Refactor: `docs/<nama-dokumen>` atau `refactor/<nama-bagian>`
3. **Gunakan Conventional Commits dengan nomor Issue:**
   ```bash
   git commit -m "feat(scope): deskripsi singkat (#no)"
   ```
   Prefix yang digunakan: `feat(...)`, `fix(...)`, `docs(...)`, `refactor(...)`, `test(...)`.
4. **Buka Pull Request (PR) ke `main`:**
   - Sertakan `Closes #<no>` dan **screenshot tampilan** (untuk perubahan UI) pada deskripsi PR.
   - Jangan melakukan merge sendiri sebelum di-review oleh **Harits (Lead)**.

---

## Log Progres Mingguan

| Minggu | Milestone | Fokus Pekerjaan | Status |
| :--- | :--- | :--- | :--- |
| **Minggu 12** | M1: Setup & Architecture | Setup struktur modular `lib/`, `ApiClient`, reusable widgets & tema, dan dokumentasi awal `README.md` | On Progress |
| **Minggu 13** | M2: Auth & Navigation 3 POV | `AuthService`, `SplashScreen`, `LoginScreen`, `RegisterScreen`, serta `BuyerShell`, `SellerShell`, `AdminShell` | Planned |
| **Minggu 14** | M3: CRUD 9 Resource | Implementasi CRUD 9 resource secara paralel (`products`, `categories`, `product_images`, `users`, `wishlists`, `reviews`, `orders`, `order_details`, `payments`) | Planned |
| **Minggu 15–16** | M4: Testing, Polish & Release | Pengujian E2E 3 POV, perbaikan UI overflow & lint, finalisasi `README.md`, build APK release | Planned |

---

## Keterangan Penggunaan AI

Sesuai ketentuan akademik mata kuliah **DPPB**, bagian ini mencatat pemanfaatan alat bantu AI selama pengembangan proyek:

- **Alat AI yang Digunakan:** *(akan dilengkapi secara berkala oleh masing-masing anggota saat pengembangan, misalnya untuk asistensi penulisan boilerplate, review kode, penyusunan dokumentasi, dan pembuatan unit/widget test)*.
- **Tanggung Jawab Akademik:** Seluruh kode dan dokumentasi yang dihasilkan telah diperiksa, dipahami, dan diuji oleh anggota tim sebelum di-commit dan di-merge ke `main`.
