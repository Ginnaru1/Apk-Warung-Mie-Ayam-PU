# DESAIN TAMPILAN

Ikuti dokumen ini untuk semua layar. Konteks proyek ada di `KONTEKS_PROYEK.md`.
Gaya terinspirasi tata letak POS bergaya Odoo (dua panel: pesanan di kiri, grid menu di kanan). Tiru **tata letaknya saja**, jangan logo, nama, atau aset Odoo.

## 1. Gaya umum
- Bersih, latar putih atau abu sangat muda, kartu membulat, tombol besar (tinggi minimal 48 dp), teks sedikit.
- Pengguna bukan orang akuntansi: label sederhana, angka besar dan jelas.
- Material 3, `useMaterial3: true`, font **Roboto** (bawaan).

### Warna
| Nama | Hex | Pemakaian |
|---|---|---|
| Primary | `#D9531E` | Tombol utama, ikon aktif, judul penting |
| Primary gelap | `#8A2F10` | Tekan/hover, aksen |
| Teks gelap | `#3B2A24` | Judul dan teks utama |
| Latar | `#FFFFFF` | Latar layar |
| Latar kartu | `#F2F2F2` | Kartu, panel |
| Pemasukan / laba | `#2E7D5B` | Angka pemasukan dan laba |
| Pengeluaran / rugi | `#C0392B` | Angka pengeluaran dan rugi |
| Peringatan/aksen | `#F2A33A` | Grafik, sorotan |
| Teks sekunder | `#5B6770` | Keterangan kecil |

### Tipografi
- Judul layar 22 sp bold; judul kartu 16 sp semibold; isi 14 sp; keterangan 12 sp.
- Angka total di kasir 28 sp bold.
- Rupiah selalu format `Rp12.000`.

### Komponen umum
- Radius kartu 12 dp, tombol 12 dp, chip 20 dp. Jarak antar elemen 8/12/16 dp.
- Tombol utama: isi warna Primary, teks putih. Tombol sekunder: outline Primary.
- Dialog konfirmasi untuk hapus/batal. Snackbar singkat untuk "Tersimpan".
- Keadaan kosong: ikon + kalimat ajakan ("Belum ada transaksi hari ini").

## 2. Navigasi
Bottom navigation 4 tab: **Beranda, Kasir, Riwayat, Laporan**.
Menu lain lewat ikon di Beranda atau ikon titik tiga: Data Menu, Pengeluaran, Pengaturan.
Layar PIN muncul sebelum navigasi utama.

## 3. Layar

### 3.1 PIN
- Logo/ikon warung + nama aplikasi di tengah atas.
- Empat kotak titik indikator PIN, numpad 3x4 di bawah.
- Pertama kali: judul "Buat PIN", minta ulang untuk konfirmasi. Berikutnya: "Masukkan PIN".
- PIN salah: getar kecil + teks merah "PIN salah".

### 3.2 Beranda (Dashboard)
Atas ke bawah:
1. Header: nama warung + tanggal hari ini.
2. Dua kartu sejajar: **Pemasukan** (hijau) dan **Pengeluaran** (merah) hari ini.
3. Kartu lebar **Laba hari ini** (Primary), angka besar.
4. Ringkasan bulan ini: pemasukan, pengeluaran, laba (tiga baris kecil).
5. Grafik batang 7 hari terakhir (pemasukan vs pengeluaran, fl_chart).
6. Daftar "Menu terlaris" (3 teratas) dengan jumlah porsi.
7. Dua tombol besar di bawah: **Mulai Kasir** dan **Catat Pengeluaran**.

### 3.3 Kasir (POS) , layar utama
**Mode landscape/tablet (lebar >= 700 dp): dua panel**
- **Panel kiri (35%) = Pesanan**
  - Judul "Pesanan" + nomor transaksi berikutnya (kecil) + toggle jenis pesanan (Makan di tempat | Bungkus).
  - Daftar item: tiap baris nama menu, `jumlah x harga`, subtotal; tombol `-` `+` dan ikon sampah; ikon catatan untuk menambah catatan item (muncul di bawah nama, miring).
  - Baris ringkasan: Subtotal, Diskon (ketuk untuk ubah), **Total** (besar).
  - Tombol besar **Bayar** (Primary) di dasar panel. Nonaktif jika keranjang kosong.
  - Tombol kecil "Kosongkan".
- **Panel kanan (65%) = Menu**
  - Atas: kolom pencarian.
  - Baris chip kategori (Semua, Mie, Tambahan, Minuman), bisa digeser.
  - Grid kartu menu (3 sampai 4 kolom): nama (maks 2 baris) dan harga. Foto opsional, jangan wajib. Ketuk kartu = tambah 1 ke pesanan. Kartu yang sudah di keranjang menampilkan badge jumlah.

**Mode portrait/HP (lebar < 700 dp): satu panel**
- Atas: pencarian + chip kategori. Tengah: grid menu 2 kolom.
- Bar bawah tetap: "`N item` , Total Rp..." + tombol **Lihat Pesanan**. Ketuk = bottom sheet berisi daftar pesanan, diskon, jenis pesanan, tombol **Bayar**.

### 3.4 Pembayaran
- Judul "Pembayaran", total tagihan besar di atas.
- Pilihan metode: chip **Tunai | QRIS | Transfer**.
- Tunai: input "Uang diterima" (numpad kustom), tombol nominal cepat (**Uang pas**, 10.000, 20.000, 50.000, 100.000), baris **Kembalian** besar berwarna hijau (merah + peringatan jika uang kurang).
- QRIS/Transfer: tampilkan teks "Pelanggan membayar via QRIS/Transfer", bayar otomatis = total.
- Tombol **Selesaikan Transaksi**. Setelah sukses, buka layar Nota.

### 3.5 Nota
- Gaya struk: nama warung, alamat, nomor transaksi, tanggal-jam, jenis pesanan, daftar item (nama, jumlah x harga, subtotal, catatan), subtotal, diskon, total, bayar, kembalian, metode, footer "Terima kasih".
- Tombol: **Pesanan Baru** (utama), **Simpan PDF**, **Bagikan**.

### 3.6 Riwayat
- Atas: pemilih tanggal (default hari ini) + pencarian nomor transaksi.
- Daftar kartu transaksi: nomor, jam, jumlah item, total, chip metode bayar. Transaksi batal diberi label merah "Batal" dan angka dicoret.
- Ketuk kartu = layar Detail: semua item, ringkasan pembayaran, tombol **Cetak Ulang Nota** dan **Batalkan Transaksi** (dialog konfirmasi + isian alasan).

### 3.7 Pengeluaran
- Daftar pengeluaran per tanggal (kartu: kategori, keterangan, nominal merah, tanggal). Total hari/bulan ditampilkan di atas.
- Tombol melayang (FAB) **+ Tambah**. Form: tanggal (default hari ini), kategori (dropdown), keterangan (opsional), nominal (input Rupiah). Geser kartu untuk ubah/hapus (konfirmasi).

### 3.8 Laporan
- Pilihan periode: chip **Hari ini | Bulan ini | Rentang tanggal**.
- Kartu ringkasan: Pemasukan, Pengeluaran, **Laba/Rugi** (hijau jika positif, merah jika negatif), Jumlah transaksi, Rata-rata per transaksi.
- Grafik pemasukan vs pengeluaran.
- Tabel pengeluaran per kategori.
- Tabel penjualan per menu (nama, porsi, total) urut terlaris.
- Tombol **Ekspor PDF**.

### 3.9 Data Menu
- Daftar menu per kategori, saklar aktif/nonaktif, FAB **+ Tambah Menu**.
- Form menu: nama, harga (input Rupiah), kategori (dropdown), aktif (saklar). Kelola kategori lewat tombol "Kelola Kategori".

### 3.10 Pengaturan
- Profil warung (nama, alamat, teks footer nota), Ubah PIN, Kelola kategori pengeluaran, Cadangkan/Pulihkan data, Tentang aplikasi.

## 4. Perilaku dan validasi
- Input uang memakai keyboard angka dan otomatis diformat titik ribuan.
- Tombol Bayar nonaktif saat keranjang kosong. Selesaikan Transaksi nonaktif saat uang kurang.
- Hapus/batal selalu meminta konfirmasi.
- Setelah transaksi tersimpan, keranjang dikosongkan, dashboard dan laporan ikut diperbarui.
- Semua layar tetap nyaman dipakai di HP kecil (320 dp) tanpa teks terpotong.
