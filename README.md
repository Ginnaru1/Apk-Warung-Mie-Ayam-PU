# Kasir Warung Mie Ayam PU

Aplikasi kasir (POS) offline untuk warung Mie Ayam PU — Flutter, target Android.

Dokumen acuan proyek ada di folder [`docs/`](docs/):
- `docs/KONTEKS_PROYEK.md` — ruang lingkup, teknologi, skema database, aturan bisnis
- `docs/DESAIN.md` — warna, tipografi, dan tata letak tiap layar
- `docs/CARA_JALANKAN.md` — cara menjalankan + panduan tes manual tiap modul
- `docs/CARA_BUILD_IOS.md` — cara build & pasang di iPhone (butuh macOS)

## Cara menjalankan

Di Windows (PowerShell / CMD):

```bat
cd D:\Ai\PPL
flutter pub get
flutter run
```

Atau pakai helper yang sudah menyiapkan `JAVA_HOME`, `ANDROID_HOME`, dan `PATH`:

```bat
D:\Ai\fl.bat run
D:\Ai\fl.bat analyze
D:\Ai\fl.bat build apk --release
```

APK hasil build ada di `build\app\outputs\flutter-apk\`.

## Lokasi tools (terpasang di D:\Ai)

| Tool | Path |
|---|---|
| Flutter 3.50.1 | `D:\Ai\flutter` |
| Android SDK (platform 36, build-tools 36, NDK 28.2) | `D:\Ai\android-sdk` |
| JDK 17 | `C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot` |

## Status pengerjaan

- [x] **Modul 1** — Kerangka proyek, tema, DatabaseHelper + seed, Login PIN (buat / verifikasi / ubah / kunci)
- [x] **Modul 2** — Data menu & kategori (daftar per kategori, saklar aktif, form menu, kelola kategori)
- [x] **Modul 3** — Kasir (POS), pembayaran, nota digital
- [x] **Modul 4** — Riwayat transaksi (daftar per tanggal, detail, batal) + bottom navigation 4 tab
- [x] **Modul 5** — Pengeluaran (daftar per tanggal, total hari/bulan, form, kategori)
- [x] **Modul 6** — Laporan & grafik (periode, ringkasan, menu terlaris, pengeluaran per kategori)
- [x] **Modul 7** — Dashboard (hari ini, bulan ini, grafik 7 hari, menu terlaris, tombol cepat)
- [x] **Modul 8** — Nota & laporan PDF, pengaturan, backup/restore

**Semua modul Tahap 1–3 selesai.**


## Catatan perbaikan

- **2026-11-30** — Tombol "Selesaikan Transaksi" berputar terus (deadlock: query nomor
  transaksi memakai koneksi `db` di dalam `db.transaction`). Diperbaiki dengan
  meneruskan `txn` ke `nomorBerikutnya()`; ditambah test regresi `test/transaksi_simpan_test.dart`.

## Struktur kode

```
lib/
  main.dart          start aplikasi
  app.dart           tema + routing awal (gerbang PIN)
  core/              constants.dart (warna/ukuran/teks), format.dart (rupiah/tanggal)
  data/
    database_helper.dart   satu-satunya akses SQLite
    models/                model tiap tabel
    repositories/          akses data + logika laporan (menyusul)
  providers/         state management (auth_provider sudah ada)
  screens/           auth/ dashboard/ kasir/ ...
  widgets/           widget yang dipakai ulang
```

Alur data wajib: **UI → Provider → Repository → DatabaseHelper**. UI tidak memanggil SQLite langsung.
Aplikasi kasir untuk warung mie ayam, dibuat dengan Flutter.
