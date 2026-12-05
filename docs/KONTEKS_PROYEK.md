# KONTEKS PROYEK

Baca file ini dulu sebelum menulis kode apa pun. Desain tampilan ada di `DESAIN.md`.

## 1. Ringkasan
- Nama aplikasi: **Kasir Warung Mie Ayam PU**
- Jenis: aplikasi mobile Android (Flutter) untuk kasir (Point of Sale), pencatatan pengeluaran, dan laporan laba rugi.
- Pengguna: pemilik warung (satu pengguna). Tidak ada multi-user.
- Mitra: Warung Mie Ayam PU, warung kecil, pelanggan relatif tidak terlalu ramai.
- Konteks: tugas Proyek Perangkat Lunak (mahasiswa). Kode harus mudah dibaca dan dijelaskan.

## 2. Masalah yang diselesaikan
Pemilik tidak mencatat penjualan dan pengeluaran secara teratur, sehingga tidak tahu untung bersih. Aplikasi mencatat penjualan saat transaksi terjadi (POS), mencatat pengeluaran sederhana, lalu menghitung laba rugi otomatis.

## 3. Teknologi (wajib)
| Komponen | Pilihan |
|---|---|
| Framework | Flutter (Dart), target Android |
| Database | SQLite lewat paket `sqflite` + `path` |
| State management | `provider` |
| Grafik | `fl_chart` |
| Format angka/tanggal | `intl` (locale `id_ID`, Rupiah, `dd/MM/yyyy`) |
| PIN | `shared_preferences`, simpan **hash** PIN (paket `crypto`), jangan simpan PIN polos |
| Nota/laporan PDF | `pdf` + `printing` atau `share_plus` |

Aplikasi harus jalan **offline sepenuhnya**. Tidak ada server, tidak ada Firebase.

## 4. Arsitektur (berlapis sederhana)
- **Presentation**: `screens/`, `widgets/`, `providers/`
- **Repository**: `data/repositories/` (akses data + logika hitung laporan)
- **Data**: `data/database_helper.dart`, `data/models/`

UI tidak boleh memanggil SQLite langsung. UI -> Provider -> Repository -> DatabaseHelper.

## 5. Struktur folder
```
lib/
  main.dart
  app.dart                    (tema, routing, bottom navigation)
  core/
    constants.dart            (warna, ukuran, teks tetap)
    format.dart               (rupiah, tanggal)
  data/
    database_helper.dart
    models/                   (menu, kategori_menu, transaksi, detail_transaksi,
                               kategori_pengeluaran, pengeluaran)
    repositories/             (menu_repo, transaksi_repo, pengeluaran_repo, laporan_repo)
  providers/                  (auth_provider, menu_provider, kasir_provider,
                               transaksi_provider, pengeluaran_provider, laporan_provider)
  screens/
    auth/ dashboard/ kasir/ pembayaran/ nota/ riwayat/ pengeluaran/
    laporan/ menu/ pengaturan/
  widgets/                    (kartu_menu, baris_item_pesanan, kartu_ringkasan,
                               tombol_nominal, input_rupiah)
```

## 6. Skema database (SQLite)
```sql
CREATE TABLE kategori_menu (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL
);

CREATE TABLE menu (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL,
  harga INTEGER NOT NULL,            -- rupiah, bilangan bulat
  kategori_id INTEGER REFERENCES kategori_menu(id),
  aktif INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE transaksi (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nomor TEXT NOT NULL UNIQUE,        -- contoh: TRX-20261130-001
  waktu TEXT NOT NULL,               -- ISO 8601
  jenis_pesanan TEXT NOT NULL,       -- 'makan_di_tempat' | 'bungkus'
  subtotal INTEGER NOT NULL,
  diskon INTEGER NOT NULL DEFAULT 0,
  total INTEGER NOT NULL,
  bayar INTEGER NOT NULL,
  kembalian INTEGER NOT NULL,
  metode_bayar TEXT NOT NULL,        -- 'tunai' | 'qris' | 'transfer'
  status TEXT NOT NULL DEFAULT 'selesai',  -- 'selesai' | 'batal'
  alasan_batal TEXT
);

CREATE TABLE detail_transaksi (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  transaksi_id INTEGER NOT NULL REFERENCES transaksi(id),
  menu_id INTEGER REFERENCES menu(id),
  nama_menu TEXT NOT NULL,           -- salinan nama saat transaksi
  harga_satuan INTEGER NOT NULL,     -- salinan harga saat transaksi
  jumlah INTEGER NOT NULL,
  subtotal INTEGER NOT NULL,
  catatan TEXT
);

CREATE TABLE kategori_pengeluaran (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL
);

CREATE TABLE pengeluaran (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tanggal TEXT NOT NULL,
  kategori_id INTEGER REFERENCES kategori_pengeluaran(id),
  keterangan TEXT,
  jumlah INTEGER NOT NULL
);
```
Data awal (seed):
- Kategori menu: Mie, Tambahan, Minuman.
- Contoh menu (ganti dengan menu asli): Mie Ayam, Mie Ayam Bakso, Mie Ayam Pangsit, Bakso, Pangsit Goreng, Es Teh, Teh Hangat.
- Kategori pengeluaran: Bahan Baku, Gas, Listrik, Upah, Lain-lain.

## 7. Aturan bisnis penting
- Semua uang disimpan sebagai **integer rupiah**, bukan double.
- `total = subtotal - diskon`. `kembalian = bayar - total`. Tolak jika `bayar < total` (kecuali metode non-tunai, bayar otomatis = total).
- Transaksi **batal** tidak dihitung ke laporan, tetapi tetap tampil di riwayat dengan label "Batal".
- Harga dan nama menu disalin ke `detail_transaksi`, jadi mengubah harga menu tidak mengubah riwayat.
- Menu yang sudah pernah dipakai transaksi **tidak boleh dihapus**, hanya dinonaktifkan.
- **Laba rugi** = total pemasukan (transaksi selesai) - total pengeluaran, pada periode yang sama.
- Nomor transaksi: `TRX-YYYYMMDD-NNN`, NNN naik per hari mulai 001.

## 8. Daftar fitur dan tahap pengerjaan

### Tahap 1 (inti)
1. Login PIN (buat PIN saat pertama, ubah PIN).
2. Data menu: tambah, ubah, nonaktifkan, kategori menu.
3. **Kasir (POS)**: grid menu per kategori + pencarian, keranjang (tambah/kurang/hapus), catatan per item, jenis pesanan (makan di tempat/bungkus), diskon opsional (nominal atau persen), pembayaran (tunai dengan tombol nominal cepat dan uang pas, QRIS/transfer sebagai label), kembalian otomatis, simpan transaksi.
4. Riwayat transaksi: daftar per tanggal, detail, batalkan transaksi (konfirmasi + alasan).

### Tahap 2
5. Pencatatan pengeluaran sederhana (tanggal, kategori, keterangan, nominal; ubah/hapus).
6. Laporan laba rugi harian, bulanan, rentang tanggal; jumlah transaksi; rata-rata per transaksi; menu terlaris; grafik pemasukan vs pengeluaran.
7. Dashboard: pemasukan, pengeluaran, laba hari ini; ringkasan bulan ini; grafik 7 hari; tombol cepat.

### Tahap 3 (tambahan)
8. Nota digital: pratinjau, simpan PDF, bagikan (WhatsApp).
9. Ekspor laporan PDF.
10. Tahan pesanan (hold) dan lanjutkan.
11. Profil warung (nama, alamat, footer nota), kelola kategori pengeluaran, backup/restore.

## 9. Aturan menulis kode
- Bahasa UI: **Bahasa Indonesia** sederhana.
- Nama file dan class: Inggris/Indonesia konsisten (contoh `kasir_screen.dart`, `TransaksiRepository`).
- Beri **komentar singkat berbahasa Indonesia** pada logika penting (hitung total, simpan transaksi, laporan).
- Fungsi pendek, satu tugas. Hindari file di atas ~300 baris; pecah jadi widget.
- Validasi input (nominal kosong/0, jumlah negatif) dengan pesan jelas.
- Jangan menyalin kode atau aset dari aplikasi lain. Boleh terinspirasi tata letak.
- Jangan menambah paket di luar tabel teknologi tanpa bertanya.

## 10. Cara kerja per prompt
- Kerjakan **satu modul per prompt**, dimulai dari Tahap 1.
- Setelah selesai tiap modul: jelaskan file yang dibuat/diubah, cara menjalankan, dan cara mengetesnya.
- Jika ada yang tidak jelas, **tanya dulu**, jangan menebak.
- Pastikan `flutter analyze` bersih sebelum menyatakan selesai.
