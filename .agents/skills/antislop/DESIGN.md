# DESIGN.md — Mobile App Design System & UI Specification (v2)

> Aplikasi manajemen barang, restock, dan penjualan toko (Flutter + `mobile_scanner`).
> Referensi visual: _Editorial Dark Mode_ — latar charcoal, kartu sage, tipografi serif + sans, aksen terracotta.

---

## 1. Visual Concept & Prinsip Desain

**Editorial Dark Mode**: tenang, lega, dan hangat. Bukan tampilan kasir yang padat.

Prinsip utama:

1. **Satu fokus per layar.** Setiap layar punya satu kartu sorotan (Sage) atau satu aksi utama (pill putih). Elemen lain mundur.
2. **Serif untuk "suara", sans untuk "data".** Serif dipakai pada judul, sapaan, dan angka hero. Sans dipakai pada semua angka operasional (harga, stok, jumlah).
3. **Warna punya tugas tunggal.** Sage = sorotan/terpilih (konten), Terracotta = progres & status aktif, Merah = bahaya, Hijau = sukses, Kuning = dekorasi. Jangan dicampur.
4. **Flat & berlapis.** Tanpa bayangan berat. Kedalaman dibentuk oleh tingkat permukaan (Canvas → Surface → Surface Raised) dan border 1px.
5. **Sentuhan besar.** Target sentuh minimal 48×48 dp karena dipakai sambil melayani pembeli.

---

## 2. Color Tokens

### 2.1 Neutral & Surface

| Token            | Hex             | Penggunaan                                                                                                   |
| :--------------- | :-------------- | :----------------------------------------------------------------------------------------------------------- |
| `canvas`         | `#181A1B`       | Latar layar.                                                                                                 |
| `surface`        | `#222426`       | Kartu, tile kategori, item list, input.                                                                      |
| `surface-raised` | `#2B2D30`       | Kartu di dalam kartu, badge kotak, tombol sekunder (mis. "Join"-style), chip tidak aktif, tombol ikon bulat. |
| `surface-sheet`  | `#1E2022`       | Bottom sheet & dialog.                                                                                       |
| `stroke`         | `#383B3E`       | Border 1px kartu & input, pemisah halus.                                                                     |
| `scrim`          | `#000000` @ 60% | Overlay di belakang bottom sheet / scanner.                                                                  |

### 2.2 Brand & Aksen

| Token             | Hex             | Penggunaan                                                                                      |
| :---------------- | :-------------- | :---------------------------------------------------------------------------------------------- |
| `sage`            | `#4A5D4E`       | Hero Card, tab segmented aktif, ikon-tile item terpilih.                                        |
| `sage-soft`       | `#3A4A3E`       | Latar tile ikon pada list (varian lebih gelap dari sage).                                       |
| `terracotta`      | `#E8775A`       | **Progress ring/chart, chip tanggal aktif, tombol tab aktif di bottom nav, titik data grafik.** |
| `terracotta-soft` | `#E8775A` @ 18% | Area di bawah grafik, track ring yang terisi sebagian.                                          |
| `sun`             | `#F2C94C`       | Ilustrasi dekoratif, ikon badge, indikator restock.                                             |

### 2.3 Teks

| Token            | Hex       | Penggunaan                                         |
| :--------------- | :-------- | :------------------------------------------------- |
| `text-primary`   | `#F2F2F2` | Judul, nama barang, nominal.                       |
| `text-secondary` | `#A3A3A3` | Satuan, subjudul, caption, label tile tidak aktif. |
| `text-disabled`  | `#6B6E70` | Teks/tombol nonaktif.                              |
| `on-cta`         | `#181A1B` | Teks di atas tombol putih.                         |
| `on-sage`        | `#FFFFFF` | Teks di atas Hero Card.                            |

### 2.4 Status

| Token         | Hex             | Penggunaan                                                  |
| :------------ | :-------------- | :---------------------------------------------------------- |
| `danger`      | `#EB5757`       | Stok di bawah minimum, transaksi ditolak, titik notifikasi. |
| `danger-soft` | `#EB5757` @ 14% | Latar badge/banner peringatan.                              |
| `success`     | `#6FCF97`       | Laba positif, transaksi berhasil.                           |
| `warning`     | `#F2C94C`       | Stok mendekati minimum (opsional).                          |

### 2.5 Aturan Kontras & Pembeda Warna

- Terracotta dan Danger berdekatan. **Jangan memakai terracotta untuk menandakan masalah.** Status "stok rendah" selalu memakai `danger` **plus ikon** (⚠) dan teks, tidak hanya warna.
- Teks putih di atas `terracotta` hanya untuk teks ≥ 16px SemiBold (kontras ± 3:1). Untuk teks kecil di atas terracotta gunakan `on-cta` (`#181A1B`).
- `text-secondary` di atas `surface` sudah ≥ 5:1. Jangan memakai warna lebih gelap dari `text-disabled` untuk teks yang perlu dibaca.

---

## 3. Typography

| Peran               | Rekomendasi                           | Alternatif                 |
| :------------------ | :------------------------------------ | :------------------------- |
| **Serif (Display)** | `Fraunces` (opsi optical size "soft") | `Instrument Serif`, `Lora` |
| **Sans (UI)**       | `Plus Jakarta Sans`                   | `Inter`, `DM Sans`         |

Aturan:

- Serif: sapaan, judul layar, judul seksi, judul Hero, label tab/segmented, angka besar di Hero.
- Sans: tombol, label menu, harga (`Rp`), stok, jumlah, input, caption.
- **Italic serif untuk kata kunci** di judul Hero (maks. 1–2 kata per judul). Contoh: _"Laba bersih Anda hari ini **Rp2.000**"_ dengan kata _"hari ini"_ diberi italic.
- Semua angka uang & stok memakai `FontFeature.tabularFigures()` agar sejajar vertikal.
- Format uang: `Rp1.100` (titik ribuan, tanpa spasi, tanpa desimal). Satuan stok: `10 pcs`.

| Style            | Font  | Size / Weight                     | Line Height |
| :--------------- | :---- | :-------------------------------- | :---------- |
| `hero-headline`  | Serif | 28 / Regular (+ Italic aksen)     | 1.2         |
| `screen-title`   | Serif | 20 / Medium                       | 1.3         |
| `section-title`  | Serif | 18 / Medium                       | 1.3         |
| `greeting-muted` | Serif | 14 / Regular, `text-secondary`    | 1.3         |
| `greeting-name`  | Serif | 18 / Medium                       | 1.3         |
| `metric-large`   | Serif | 32 / Regular                      | 1.1         |
| `item-title`     | Sans  | 16 / SemiBold                     | 1.4         |
| `body`           | Sans  | 14 / Regular                      | 1.5         |
| `caption`        | Sans  | 12–13 / Regular, `text-secondary` | 1.4         |
| `button`         | Sans  | 16 / SemiBold                     | 1.0         |
| `badge`          | Sans  | 12 / Medium                       | 1.2         |
| `numeric`        | Sans  | 14–16 / Medium, tabular           | 1.3         |

Hormati pengaturan ukuran font sistem (text scale hingga 1.3×). Hero Card harus bisa tumbuh tinggi, bukan memotong teks.

---

## 4. Spacing, Radius, Elevation

**Skala spasi (4pt):** `4 · 8 · 12 · 16 · 20 · 24 · 32`

- Padding horizontal layar: `20`
- Jarak antar seksi: `24`
- Padding dalam kartu: `16` (Hero: `20`)
- Jarak antar item list: `12`
- Jarak tile horizontal: `8`

| Elemen                                                       | Radius                                       |
| :----------------------------------------------------------- | :------------------------------------------- |
| Hero Card                                                    | `24`                                         |
| Kartu standar, tile kategori, item list                      | `16`                                         |
| Input field                                                  | `14`                                         |
| Badge kotak (jumlah transaksi / SKU)                         | `12`                                         |
| Tombol utama, chip, tab segmented, tombol "Join"-style kecil | `999` (pill)                                 |
| Tombol ikon (kembali, bagikan, lonceng)                      | lingkaran penuh                              |
| Avatar toko                                                  | bentuk _scallop/cloud_ (opsional: lingkaran) |
| Bottom sheet                                                 | `28` (hanya sudut atas)                      |

**Elevation:** tidak ada drop shadow. Pemisahan hanya lewat tingkat warna permukaan dan `1px stroke`. Pengecualian: bottom nav melayang boleh memakai bayangan sangat halus (`blur 24, #000 @ 35%`) agar terpisah dari konten.

---

## 5. Iconography & Ilustrasi

- Ikon **line-art**, stroke `1.75px`, sudut membulat, ukuran `24` (tile kategori `28`).
- Warna ikon: `text-primary` untuk aktif, `text-secondary` untuk tidak aktif.
- Ilustrasi Hero: karakter flat sederhana (outline hitam + isian `sun`), ukuran ± 72–88px di kanan atas. Tema toko: kardus, keranjang, atau timbangan yang "ceria". Satu ilustrasi per Hero Card, bukan dekorasi tambahan di tempat lain.
- Paket ikon yang disarankan: `lucide_icons` atau `phosphor_flutter` (varian _regular_/_light_).

---

## 6. Core Components

### 6.1 Header Bar

- **Kiri:** avatar toko (scallop, 48px) + dua baris teks: `greeting-muted` ("Selamat datang") dan `greeting-name` (nama toko/pemilik).
- **Kanan:** tombol lonceng (tanpa latar) dengan titik `danger` bila ada alert, lalu **badge kotak** (`surface-raised`, radius 12, tinggi 40) berisi ikon + angka (mis. jumlah transaksi hari ini).
- Pada layar dalam: tombol kembali bulat (`surface-raised`, 40px) di kiri, judul serif di tengah, tombol aksi bulat (mis. bagikan laporan) di kanan.

### 6.2 Hero Card (Sage)

- Latar `sage`, radius 24, padding 20.
- Judul serif `hero-headline` dengan kata italic, maksimal 3 baris, lebar teks dibatasi agar tidak menabrak ilustrasi.
- Deskripsi 1–2 baris `body`, `on-sage` @ 90%.
- Ilustrasi `sun` di kanan atas.
- **Tombol pill putih** lebar penuh, tinggi 52, teks `on-cta`. Hanya satu tombol di Hero.

### 6.3 Section Header

- Kiri: `section-title` (serif). Kanan: tautan "Lihat semua ›" (`body`, `text-primary`, ikon chevron kecil).

### 6.4 Quick Action / Category Tile

- Persegi panjang vertikal ± 76×84 (rasio ≈ 0.9), `surface`, border `stroke`, radius 16.
- Ikon di atas, label `caption` di bawah. Aktif/ditekan: ikon dan label menjadi `text-primary`, latar `surface-raised`.
- Daftar horizontal dengan **peek** tile berikutnya terpotong di tepi kanan (menandakan bisa digeser).
- Isi: **Barang · Restock · Jual · Scan · Laporan**.

### 6.5 Progress Ring Card

- Kartu `surface` (± 104 lebar, 3 kartu terlihat sebagian dengan peek).
- Ring 56px, track `stroke`, progres `terracotta` (stroke 6, ujung bulat), dengan angka di tengah (`numeric`) dan satuan kecil di bawahnya.
- Di bawah ring: label (mis. "Stok aman", "Di bawah min.").
- Tap membuka daftar rinci.

### 6.6 Segmented Tabs

- Dua segmen dalam wadah `surface-raised`, radius 999.
- Aktif: latar `sage`, ikon + label serif putih. Tidak aktif: latar transparan, `text-secondary`.
- Dipakai di Laporan (Ringkasan | Riwayat) dan Barang (Semua | Stok Rendah).

### 6.7 Date Chips (Pemilih Tanggal)

- Baris horizontal, tiap chip ± 48×64, radius 16.
- Isi: singkatan hari (`caption`) + tanggal (`item-title`).
- Aktif: latar `terracotta`, teks `on-cta`. Tidak aktif: `surface` dengan border `stroke`.
- Di bawahnya, baris ringkas tanggal terpilih (ikon kalender + "Sel, 12 Des 2026") yang membuka date picker penuh.

### 6.8 List Item (Barang / Transaksi)

- Kartu `surface`, radius 16, padding 16, tinggi minimum 72.
- Kiri: tile ikon 44px (`sage-soft`, radius 12).
- Tengah: nama barang (`item-title`), satuan + harga (`caption`).
- Kanan: nilai utama (stok atau laba, `numeric`) dan badge status.
- **Badge stok:** netral (`surface-raised`, teks `text-secondary`) bila aman; `danger-soft` + teks/ikon `danger` bila di bawah minimum.
- Tombol aksi kecil (mis. "Restock"): pill `surface-raised`, tinggi 36, teks `body` SemiBold.

### 6.9 Input Field

- Latar `surface`, border `stroke` 1px, radius 14, tinggi 52, label mengambang `caption`.
- Fokus: border `text-primary` 1.5px. Error: border `danger` + pesan di bawah dengan ikon.
- **Search bar:** ikon cari di kiri, ikon Scan Barcode di kanan (tap area 48px).

### 6.10 Buttons

| Varian      | Tampilan                                    | Penggunaan                       |
| :---------- | :------------------------------------------ | :------------------------------- |
| Primary     | Pill putih, teks `on-cta`, tinggi 52        | Satu aksi utama per layar/sheet. |
| Secondary   | Pill `surface-raised`, teks `text-primary`  | Aksi pendukung.                  |
| Ghost       | Teks saja + ikon                            | "Lihat semua", "Batal".          |
| Destructive | Pill `danger-soft`, teks `danger`           | Hapus barang.                    |
| Disabled    | Pill `surface-raised`, teks `text-disabled` | Validasi belum terpenuhi.        |

Tekan: skala 0.98 + sedikit perubahan kecerahan. Loading: spinner 18px menggantikan label, lebar tombol tetap.

### 6.11 Bottom Navigation (melayang)

- Kapsul melayang `surface` dengan border `stroke`, radius 28, margin 16 dari tepi bawah (hormati safe area).
- 4 tab: **Beranda · Barang · Kasir · Laporan**.
- Tab aktif: **lingkaran `terracotta` 56px** dengan ikon `on-cta` (menonjol sedikit di atas kapsul). Tab tidak aktif: ikon `text-secondary`, tanpa label atau label `caption` bila ruang cukup.
- Tombol Scan tidak di nav; ia ada di Quick Action dan di search bar.

### 6.12 Bottom Sheet & Dialog

- Latar `surface-sheet`, handle bar 36×4 `stroke`, radius atas 28, `scrim` di belakang.
- Isi: judul serif, konten, lalu satu tombol Primary di bawah (dan Ghost "Batal").
- Dipakai untuk form tambah/edit barang, form restock, dan **penolakan transaksi**.

### 6.13 Banner Peringatan (inline)

- `danger-soft` + border `danger` @ 40%, ikon ⚠, teks `body`. Contoh: _"Stok tidak mencukupi. Tersisa 3 item."_

---

## 7. Data Visualization

- **Ring:** track `stroke`, progres `terracotta`, ujung bulat, animasi 600ms ease-out.
- **Grafik area (laba per jam / per hari):** garis `terracotta` 2px, isian gradien `terracotta-soft` ke transparan, tanpa grid tebal (garis bantu `stroke` putus-putus).
- **Grafik titik (opsional, pola "dot matrix"):** titik abu `surface-raised` sebagai latar, titik terisi `terracotta` menyorot nilai, garis tren tipis di atasnya.
- Selalu tampilkan nilai teks (angka) berdampingan dengan grafik, jangan hanya visual.
- Laba positif: angka `success`; nol/negatif: `text-secondary`/`danger`.

---

## 8. Screen Architecture & Feature Mapping

### A. Beranda (Dashboard)

1. **Header:** sapaan + lonceng (titik merah bila ada stok rendah) + badge jumlah transaksi hari ini.
2. **Hero Card (Sage):** _"Laba bersih Anda hari ini **Rp2.000**"_ + deskripsi singkat + tombol putih **"Mulai Penjualan"**.
3. **Quick Actions** (judul "Menu", horizontal dengan peek): Barang, Restock, Jual, Scan, Laporan.
4. **Peringatan Stok** ("Stok Anda" + "Lihat stok"): 3 Progress Ring Card (Stok aman, Di bawah min., Perlu restock) diikuti daftar singkat barang `< stok minimum` (maks. 3, lalu "Lihat semua").

### B. Manajemen Barang

- Search bar + ikon Scan. Segmented tabs: _Semua | Stok Rendah_.
- Daftar List Item: nama, satuan, harga jual, harga pokok (rata-rata tertimbang, dibulatkan ke rupiah terdekat), badge stok.
- FAB tidak dipakai; tombol **"Tambah Barang"** berupa pill putih melayang di atas bottom nav.
- **Form Tambah/Edit (bottom sheet):** Nama, Satuan (dropdown: pcs, kg, dus, …), Harga Jual, Stok Minimum, Barcode (opsional, ikon Scan di dalam input).
- **Empty state:** ilustrasi kecil `sun` + "Belum ada barang" + tombol "Tambah Barang".

### C. Pembelian / Restock

- Pilih barang (ketik atau Scan).
- Input: **Jumlah Beli**, **Harga Beli**.
- **Kartu Preview Real-time** (`surface-raised`, tiga baris sejajar): Stok Lama · Harga Pokok Lama · **Harga Pokok Baru** (disorot, `metric-large`).
- Rumus: `(stok lama × harga pokok lama + jumlah beli × harga beli) / (stok lama + jumlah beli)`, dibulatkan ke rupiah terdekat.
- Contoh: stok `10` @ `Rp1.000` + beli `10` @ `Rp1.200` → **`Rp1.100`**.
- Tombol Primary: "Simpan Restock". Berhasil → toast `success` + kembali ke daftar.

### D. Penjualan (Kasir)

- Pilih barang (ketik atau Scan). Keranjang berupa List Item dengan stepper jumlah (− / +, target 48px).
- **Estimasi Laba Transaksi** (kartu terpisah, transparan): `(harga jual − harga pokok) × jumlah terjual`.
- Contoh: jual `5` (`Rp1.500` − `Rp1.100`) → Laba **`Rp2.000`**.
- **Validasi stok kurang:** jika `jumlah jual > stok tersedia` (stok `3`, jual `4`):
  - Input jumlah berborder `danger`.
  - Banner inline: _"Stok tidak mencukupi. Tersisa 3 item."_
  - Tombol **Bayar nonaktif**. Transaksi tidak dapat disimpan.
  - Jika tetap dipaksa (mis. dari scan), tampilkan bottom sheet penolakan dengan satu tombol "Mengerti".

### E. Laporan Laba Harian

- Date Chips (7 hari terakhir) + baris tanggal lengkap yang membuka date picker.
- **Kartu Sage:** _Total Laba Bersih Harian_ (`metric-large`).
- Dua kartu ringkas berdampingan: **Total Transaksi** dan **Total Barang Terjual** (opsional dengan mini area chart).
- Segmented tabs: _Ringkasan | Riwayat_. Riwayat berisi List Item transaksi dengan jam, jumlah barang, dan laba per transaksi (`success`).
- **Empty state:** "Belum ada penjualan di tanggal ini".

### F. Barcode Scanner (`mobile_scanner`)

- Layar kamera penuh dengan `scrim` gelap di luar bingkai.
- Bingkai fokus persegi membulat radius 24, **hanya empat sudut** berwarna putih (stroke 4), garis pindai tipis `sage` bergerak vertikal.
- Teks bantu serif di atas: _"Arahkan ke **barcode** barang"_.
- Kontrol bawah (kapsul gelap transparan, blur): Senter (torch), Input manual, Tutup.
- Barcode terdeteksi → haptic ringan + aksi sesuai konteks (buka detail barang, isi form restock, atau tambah ke keranjang penjualan). Barcode tidak dikenal → bottom sheet "Barang belum terdaftar" + tombol "Tambah Barang".

---

## 9. States & Feedback

| State   | Perilaku                                                                            |
| :------ | :---------------------------------------------------------------------------------- |
| Loading | Skeleton `surface` → `surface-raised` (shimmer halus), bukan spinner layar penuh.   |
| Empty   | Ilustrasi kecil + judul serif + satu tombol aksi.                                   |
| Error   | Banner inline `danger-soft`; error fatal memakai bottom sheet.                      |
| Sukses  | Toast pill `surface-raised` dengan ikon `success`, hilang otomatis 2.5 detik.       |
| Offline | Strip tipis `warning` di bawah header: "Mode offline — data disimpan di perangkat". |

---

## 10. Motion

- Durasi: 150–250ms untuk transisi UI, 600ms untuk animasi ring/grafik. Kurva `easeOutCubic`.
- Navigasi antar layar: fade + slide 16px. Bottom sheet: slide-up dengan sedikit overshoot.
- Angka laba/harga baru **menghitung naik** (count-up 400ms) saat berubah.
- Hormati `MediaQuery.disableAnimations` (kurangi gerak).

---

## 11. Aksesibilitas

- Target sentuh ≥ 48×48dp. Jarak antar target ≥ 8dp.
- Status tidak boleh hanya warna: selalu tambahkan ikon atau teks.
- Semantik label untuk ring/grafik (mis. "Stok aman 18 dari 24 barang").
- Dukung text scale hingga 1.3× tanpa teks terpotong.
- Fokus keyboard/switch terlihat (outline putih 2px).

---

## 12. Implementasi Flutter (Token Ringkas)

```dart
class AppColors {
  static const canvas = Color(0xFF181A1B);
  static const surface = Color(0xFF222426);
  static const surfaceRaised = Color(0xFF2B2D30);
  static const surfaceSheet = Color(0xFF1E2022);
  static const stroke = Color(0xFF383B3E);
  static const sage = Color(0xFF4A5D4E);
  static const sageSoft = Color(0xFF3A4A3E);
  static const terracotta = Color(0xFFE8775A);
  static const sun = Color(0xFFF2C94C);
  static const textPrimary = Color(0xFFF2F2F2);
  static const textSecondary = Color(0xFFA3A3A3);
  static const textDisabled = Color(0xFF6B6E70);
  static const danger = Color(0xFFEB5757);
  static const success = Color(0xFF6FCF97);
}

class AppRadius {
  static const hero = 24.0, card = 16.0, input = 14.0, badge = 12.0, pill = 999.0;
}

class AppSpace {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 20.0, xxl = 24.0;
}
```

Gunakan `ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: AppColors.canvas)` dan definisikan `TextTheme` dari tabel tipografi (serif untuk `headline*`/`title*`, sans untuk `body*`/`label*`). Format rupiah dengan `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0)`.

---

## 13. Daftar Perubahan dari v1

- **Terracotta** kini juga dipakai untuk status aktif (chip tanggal, tab nav aktif), tidak hanya progress. Danger dipisahkan jelas dari terracotta.
- **Badge** header diubah menjadi kotak membulat (radius 12), sesuai referensi, bukan pill.
- Ditambah token `surface-raised`, `sage-soft`, `text-disabled`, `danger-soft`, `scrim`.
- Ditambah komponen: segmented tabs, date chips, list item, bottom navigation melayang, banner peringatan, tombol ikon bulat.
- Ditambah panduan data viz, empty/loading/error state, motion, aksesibilitas, dan token Flutter.
- Penambahan aturan kontras (teks putih di terracotta) dan format rupiah.
- Layar scanner dilengkapi alur barcode tidak dikenal; layar kasir dilengkapi alur penolakan stok yang tegas.
