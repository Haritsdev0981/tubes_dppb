# Panduan Urutan Pengerjaan Tim — TELOVED (Tugas Besar DPPB)

Dokumen ini adalah panduan praktis langkah demi langkah bagi seluruh anggota tim untuk mengembangkan aplikasi **TELOVED** (*Campus-Based Preloved Marketplace* — 3 POV: **Buyer**, **Seller**, **Admin**) secara rapi, terstruktur, dan bebas *merge conflict*.

- **Repository GitHub:** https://github.com/Haritsdev0981/tubes_dppb
- **Daftar Issues:** https://github.com/Haritsdev0981/tubes_dppb/issues
- **Milestones:** https://github.com/Haritsdev0981/tubes_dppb/milestones

### Anggota Tim
| Nama | NIM | GitHub | Peran |
| :--- | :--- | :--- | :--- |
| **Harits** | `607012500069` | `@Haritsdev0981` | Lead, Core/Catalog/Products, Reviewer & Merger |
| **Aurellia Novitri Putri Riyanto (Aurel)** | `607012500034` | `@aureelnp` | Auth Multi-Role, Users, Wishlists & Reviews |
| **Alfarezi Basir (Ares)** | `607012500036` | `@alfarezi170107-ux` | Orders, Order Details, Payments & E2E Testing |

---

## 1. Alur Kerja Wajib Setiap Mengerjakan 1 Issue

Setiap anggota **wajib** mengikuti 6 langkah ini setiap kali mengambil 1 Issue dari GitHub:

### Langkah 1 — Cek Issue & Ambil Update Terbaru dari `main`
Buka tab **Issues** di GitHub, pilih Issue yang di-assign ke kamu, lalu pastikan branch `main` lokal sudah paling baru:
```bash
git checkout main
git pull origin main
```

### Langkah 2 — Buat Branch Sesuai Nama Rekomendasi di Issue
Buat branch baru dari `main` sesuai nama yang tertera di deskripsi Issue:
```bash
# Contoh:
git checkout -b feat/setup-architecture-harits
```
Format penamaan branch:
- Fitur baru: `feat/<nama-fitur>-<nama-anggota>`
- Perbaikan bug: `fix/<nama-bug>-<nama-anggota>`
- Dokumentasi/Refactor: `docs/<nama-dokumen>` atau `refactor/<nama-bagian>`

### Langkah 3 — Kerjakan Semua Checklist di Issue
- Selesaikan seluruh poin checklist pada Issue tersebut.
- Pisahkan kode sesuai struktur folder modular (`lib/models/`, `lib/services/`, `lib/screens/`, `lib/widgets/`, `lib/utils/`).
- Jalankan `flutter analyze` dan tes langsung di emulator/HP untuk memastikan tidak ada error atau overflow.

### Langkah 4 — Commit dengan Format Conventional Commits + Nomor Issue
```bash
git add .
git commit -m "feat(auth): implementasi LoginScreen dan validasi form (#5)"
```
Contoh prefix commit: `feat(...)`, `fix(...)`, `docs(...)`, `refactor(...)`, `test(...)`.

### Langkah 5 — Push Branch & Buka Pull Request (PR) ke `main`
```bash
git push -u origin <nama-branch-kamu>
```
Lalu buka GitHub → klik **Compare & pull request** → arahkan ke branch `main`, dan isi deskripsi PR:
- Tulis `Closes #<nomor_issue>` (contoh: `Closes #5`) agar Issue otomatis tertutup saat PR di-merge.
- Lampirkan **screenshot tampilan** hasil pengerjaan.

### Langkah 6 — Review, Testing & Merge oleh Harits (Lead)
- **Harits (Lead)** melakukan code review & testing lokal/emulator terhadap PR tersebut.
- Jika **sesuai checklist Issue** → Harits klik **Merge pull request** ke `main` → Issue **auto-done (closed)**.
- Jika **belum sesuai** → Harits berikan komentar revisi di PR (jangan di-merge dan Issue jangan ditutup dulu). Anggota memperbaiki di branch yang sama lalu `git push` ulang.

---

## 2. Urutan Pengerjaan (Step-by-Step)

```text
TAHAP 1 (M1: Setup & Fondasi)
  [#1 Harits] ──► merge ke main ──► semua git pull
  [#3 Ares]   (bisa paralel bareng #1)
  [#2 Aurel]  (setelah #1 merge)
        │
        ▼
TAHAP 2 (M2: Auth Multi-Role & Navigasi 3 POV)
  [#4 Aurel] ──► [#5 Aurel]     (paralel dengan)     [#6 Harits]
        │
        ▼  (merge semua M2 ke main ──► semua git pull)
TAHAP 3 (M3: CRUD 9 Resource — Kerja Paralel 3 Orang!)
  Harits : [#8 categories] ──► [#7 products] ──► [#9 product_images]
  Aurel  : [#10 users]     ──► [#11 wishlists] ──► [#12 reviews]
  Ares   : [#13 orders]    ──► [#14 order_details] ──► [#15 payments]
        │
        ▼  (merge semua M3 ke main ──► semua git pull)
TAHAP 4 (M4: Testing, Polish & Release)
  [#16 Ares]  (paralel dengan)  [#17 Aurel]
        │
        ▼
  [#18 Harits] ──► Build APK & Siap Demo!
```

---

### Tahap 1 — M1: Setup & Architecture (Minggu 12)
> **Tujuan:** Semua anggota punya struktur folder `lib/`, package, tema UI, dan `README.md` yang seragam sebelum mulai membuat fitur.

1. **Mulai dari [#1] — Harits (`feat/setup-architecture-harits`)** *(PRIORITAS PERTAMA)*
   - Buat folder `lib/models/`, `lib/services/`, `lib/screens/` (`auth/`, `buyer/`, `seller/`, `admin/`), `lib/widgets/`, `lib/utils/`.
   - Tambahkan dependencies (`http`/`dio`, `shared_preferences`/`flutter_secure_storage`) di `pubspec.yaml`.
   - Buat `lib/utils/api_config.dart` (Base URL REST API publik) dan `lib/services/api_client.dart` (auto-header `Authorization: Bearer <token>`).
   - **Merge `#1` ke `main` secepatnya** agar Aurel dan Ares bisa langsung pakai fondasinya.

2. **Paralel bersama #1: [#3] — Ares (`docs/readme-setup-ares`)**
   - Tulis `README.md` awal (deskripsi TELOVED, identitas 3 anggota, tabel 9 resource CRUD, panduan Git Flow, placeholder URL API & log progres).
   - Buka PR → review & merge ke `main`.

3. **Setelah `#1` di-merge ke `main`: [#2] — Aurel (`feat/reusable-widgets-aurel`)**
   - Jalankan `git pull origin main` dulu.
   - Buat tema aplikasi dan widget reusable (`ProductCard`, `StatusBadge`, `LoadingWidget`, `ErrorRetryWidget`, `ConfirmDialog`, `AppSnackbar`).
   - Buka PR → review & merge ke `main`.

> **Checkpoint Tahap 1:** Semua anggota jalankan `git checkout main && git pull origin main && flutter pub get`.

---

### Tahap 2 — M2: Auth Multi-Role, Token & Navigation (Minggu 13)
> **Tujuan:** Aplikasi sudah bisa Login sebagai **Buyer**, **Seller**, atau **Admin**, menyimpan Bearer Token secara lokal, dan mengarahkan ke dashboard/menu sesuai role.

Kerjakan secara **paralel** antara Aurel dan Harits:

- **Jalur Aurel:**
  1. **[#4] (`feat/auth-service-aurel`):** Buat `AuthService` (Login POST, Register Buyer/Seller, simpan token + role, Auto-Login, handle `401`, Logout hapus token). PR → merge ke `main`.
  2. **[#5] (`feat/login-register-screen-aurel`):** Buat `SplashScreen`, `LoginScreen`, `RegisterScreen` lengkap dengan validasi form, loading, `SnackBar`, dan redirect sesuai role. PR → merge ke `main`.

- **Jalur Harits (paralel dengan Aurel):**
  1. **[#6] (`feat/multi-role-navigation-harits`):** Buat kerangka `BuyerShell`, `SellerShell`, `AdminShell` (`BottomNavigationBar` + halaman Dashboard masing-masing POV) dan routing di `main.dart`. PR → merge ke `main`.

> **Checkpoint Tahap 2:** Uji login memakai 3 akun (Buyer, Seller, Admin) dan pastikan masing-masing masuk ke shell/menu yang benar. Semua anggota jalankan `git checkout main && git pull origin main`.

---

### Tahap 3 — M3: ListView/GridView & CRUD 9 Resource (Minggu 14)
> **Tujuan:** Setiap anggota menyelesaikan **3 resource CRUD lengkap** (`GET`, `POST`, `PUT/PATCH`, `DELETE`) dengan tampilan rapi, loading indicator, error handling, `AlertDialog`, dan `SnackBar`.

Di tahap ini, **Harits, Aurel, dan Ares bekerja paralel di branch masing-masing** tanpa saling tunggu:

#### Jalur Harits (3 Resource: `categories`, `products`, `product_images`)
1. **[#8] `categories` (`feat/crud-categories-harits`):** Buat model, `CategoryService`, dan halaman Kelola Kategori (POV Admin). Kerjakan lebih dulu agar dropdown/filter kategori siap dipakai di `products`.
2. **[#7] `products` (`feat/crud-products-harits`):** Buat model, `ProductService`, Katalog `GridView.builder` min. 20 item + search/filter/detail (POV Buyer), Kelola Produk (POV Seller), dan Antrean Moderasi Approve/Reject (POV Admin).
3. **[#9] `product_images` (`feat/crud-product-images-harits`):** Buat model, `ProductImageService`, Kelola Galeri Foto Produk (POV Seller), dan pasang slider galeri `PageView` di Detail Produk (POV Buyer).

#### Jalur Aurel (3 Resource: `users`, `wishlists`, `reviews`)
1. **[#10] `users` (`feat/crud-users-aurel`):** Buat model, `UserService`, halaman Profil & Edit Profil 3 Role + tombol Logout (`AlertDialog`), pengajuan verifikasi mahasiswa, dan Manajemen Pengguna (POV Admin).
2. **[#11] `wishlists` (`feat/crud-wishlists-aurel`):** Buat model, `WishlistService`, halaman Daftar Wishlist memakai `ListView.builder` (POV Buyer), dan tombol Wishlist di Detail Produk.
3. **[#12] `reviews` (`feat/crud-reviews-aurel`):** Buat model, `ReviewService`, form Rating 1–5 & Ulasan (POV Buyer untuk pesanan `Completed`), halaman Ulasan Saya, dan daftar ulasan di Detail Produk/Seller.

#### Jalur Ares (3 Resource: `orders`, `order_details`, `payments`)
1. **[#13] `orders` (`feat/crud-orders-ares`):** Buat model, `OrderService`, Riwayat Pesanan memakai `ListView.separated` + Konfirmasi Diterima/Batal (POV Buyer), dan Daftar Pesanan Masuk + Update Status (POV Seller).
2. **[#14] `order_details` (`feat/crud-order-details-ares`):** Buat model, `OrderDetailService`, halaman Checkout (validasi stok, hitung subtotal/total, tambah/ubah qty/hapus item), dan tampilan rincian item di Detail Pesanan.
3. **[#15] `payments` (`feat/crud-payments-ares`):** Buat model, `PaymentService`, halaman Pembayaran (Transfer/QRIS/E-Wallet, cek status, retry jika `Failed`, batal), dan tampilkan status pembayaran di Detail Pesanan Seller.

> **Aturan Emas Tahap 3:** Setiap selesai 1 resource, langsung buka PR dan merge ke `main` (jangan menumpuk 3 resource dalam 1 PR). Setiap mau mulai resource berikutnya, selalu `git pull origin main`.

---

### Tahap 4 — M4: Integration, Debugging & Release (Minggu 15–16)
> **Tujuan:** Aplikasi bebas bug, bebas overflow, `flutter analyze` bersih, README lengkap, APK siap pasang, dan tim siap demo 30 menit.

1. **Kerjakan Paralel:**
   - **[#16] — Ares (`fix/e2e-api-debug-ares`):** Tes end-to-end 3 POV (Seller upload produk → Admin approve → Buyer katalog → Wishlist → Checkout → Bayar → Seller kirim → Buyer konfirmasi → Review), tes mode offline/error jaringan, dan pastikan semua 9 resource tersimpan permanen di API saat reload.
   - **[#17] — Aurel (`fix/ui-overflow-lint-aurel`):** Cek semua layar di Portrait & Landscape agar bebas overflow (garis kuning-hitam), cek `AlertDialog` & `SnackBar`, dan bersihkan semua warning `flutter analyze`.
2. **Langkah Terakhir: [#18] — Harits (`docs/final-release-harits`)**
   - Lengkapi `README.md` final (URL API publik, tabel endpoint, pembagian 9 resource, akun uji 3 role, cara run, log progres Minggu 12–16, keterangan penggunaan AI).
   - Build APK (`flutter build apk --release`) dan uji instalasi di emulator/HP Android.
   - Siapkan slide presentasi (maks. 12 slide) dan video demo cadangan (5–8 menit).

---

## 3. Checklist Cepat Sebelum Buka PR (Untuk Semua Anggota)
- [ ] Branch dibuat dari `main` terbaru dan namanya sesuai rekomendasi di Issue.
- [ ] Semua commit memakai format Conventional Commits + nomor Issue (`#no`).
- [ ] Tidak ada pemanggilan HTTP/API langsung di dalam widget halaman (harus di `lib/services/`).
- [ ] Tidak ada token yang di-hardcode di kode.
- [ ] Tidak ada render overflow di layar HP, dan `flutter analyze` tidak memunculkan error baru.
- [ ] Deskripsi PR sudah mencantumkan `Closes #<no>` dan screenshot tampilan.

## 4. Checklist Review & Testing (Untuk Harits / Lead)
Sebelum klik **Merge pull request** ke `main`:
- [ ] Cek kesesuaian kode dengan seluruh checklist di Issue terkait.
- [ ] Cek struktur folder (`models/`, `services/`, `screens/`, `widgets/`) dan penamaan (`snake_case`, `PascalCase`, `camelCase`).
- [ ] Tarik branch PR dan jalankan di emulator/HP untuk memastikan fitur benar-benar berjalan (CRUD tersimpan saat reload, loading & error tampil).
- [ ] Jika sudah lolos semua → klik **Merge** (Issue otomatis *closed*). Jika belum → tulis catatan revisi di PR.
