# Cara Menjalankan & Mengetes (Modul 1)

## 1. Buka proyek
Folder proyek: `D:\Ai\PPL`

## 2. Jalankan di HP/emulator
```bat
D:\Ai\fl.bat run
```
`fl.bat` otomatis mengatur JAVA_HOME, ANDROID_HOME, dan PATH.

Kalau muncul daftar perangkat, pilih perangkat Android. Untuk HP asli:
aktifkan **Opsi Pengembang → USB Debugging**, sambungkan kabel, lalu terima dialog izin.

## 3. Build APK
```bat
D:\Ai\fl.bat build apk --release
```
Hasil: `D:\Ai\PPL\build\app\outputs\flutter-apk\app-release.apk`
Salin ke HP dan pasang (izinkan "instal dari sumber tidak dikenal").

## 4. Cek kualitas kode
```bat
D:\Ai\fl.bat analyze
D:\Ai\fl.bat test
```

## 5. Daftar tes manual Modul 1
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Buka aplikasi pertama kali | Layar **Buat PIN** dengan 4 titik kosong dan numpad |
| 2 | Ketik 4 angka | Pindah ke layar **Ulangi PIN** |
| 3 | Ketik 4 angka berbeda | Teks merah "PIN tidak sama, coba lagi", kembali ke Buat PIN |
| 4 | Ketik PIN yang sama dua kali | Masuk ke Beranda |
| 5 | Tutup aplikasi, buka lagi | Layar **Masukkan PIN** (bukan Buat PIN) |
| 6 | Masukkan PIN salah | HP bergetar, "PIN salah", titik kosong lagi |
| 7 | Masukkan PIN benar | Masuk ke Beranda |
| 8 | Tekan ikon 🔒 di kanan atas | Kembali ke layar Masukkan PIN |
| 9 | Tekan ikon 🔑 → masukkan PIN lama | Lanjut ke "PIN baru", lalu "Ulangi PIN baru" |
| 10 | Selesaikan ubah PIN, kunci, masukkan PIN baru | Berhasil masuk |

## 6. Cek database (opsional, untuk laporan)
Buka **Device Explorer** di Android Studio → `data/data/com.kasirwarung.kasir_mie_ayam/databases/kasir_mie_ayam.db`
Isinya tabel `menu`, `kategori_menu`, `kategori_pengeluaran` yang sudah berisi data awal
(7 menu contoh, 3 kategori menu, 5 kategori pengeluaran).

---

# Modul 2 — Data Menu & Kategori

Buka dari Beranda → tombol **Data Menu**.

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Beranda → Data Menu | 7 menu contoh tampil, dikelompokkan: Mie / Tambahan / Minuman |
| 2 | Tekan **+ Tambah Menu**, isi nama kosong lalu Simpan | Muncul pesan "Nama menu wajib diisi" |
| 3 | Isi nama "Mie Ayam Jumbo", harga ketik `18000` | Kolom harga otomatis jadi `18.000` |
| 4 | Pilih kategori Mie → Simpan | Snackbar "Tersimpan", menu baru muncul di grup Mie |
| 5 | Ketuk kartu menu | Form terbuka dalam mode Ubah, data terisi |
| 6 | Ubah harga jadi `20000` → Simpan Perubahan | Harga di daftar berubah |
| 7 | Geser saklar pada kartu menu | Menu nonaktif (teks jadi abu-abu); data tidak hilang |
| 8 | Tekan ikon kategori (kanan atas) → Tambah "Snack" | Kategori baru muncul di daftar |
| 9 | Tambah kategori dengan nama yang sama (huruf besar/kecil bebas) | Ditolak: "Kategori ... sudah ada" |
| 10 | Hapus kategori yang masih punya menu | Ditolak: "masih dipakai N menu" |
| 11 | Hapus menu baru (belum pernah ditransaksikan) | Berhasil dihapus setelah konfirmasi |
| 12 | Tarik daftar ke bawah | Data dimuat ulang |

## Catatan aturan bisnis
- Menu yang **sudah dipakai transaksi** tidak bisa dihapus; aplikasi menyarankan nonaktifkan.
  (Belum bisa diuji sampai modul Kasir ada.)
- Kategori yang **masih punya menu** tidak bisa dihapus.
- Harga selalu integer rupiah; input otomatis berformat titik ribuan.

---

# Modul 3 — Kasir (POS), Pembayaran, Nota

Buka dari Beranda → **Mulai Kasir**.

## Tampilan
- **Tablet / HP landscape (lebar ≥ 700 dp):** dua panel — Pesanan di kiri (35%), grid menu di kanan (65%).
- **HP portrait:** grid menu + bar bawah "N item — Total Rp..." → tombol **Lihat Pesanan** membuka bottom sheet.

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Buka Kasir | Grid menu 7 contoh, chip kategori: Semua, Mie, Tambahan, Minuman |
| 2 | Ketuk kartu "Mie Ayam" 2× | Badge angka 2 muncul di kartu; panel pesanan berisi 1 baris jumlah 2 |
| 3 | Coba ketuk menu nonaktif | Tidak muncul di grid (nonaktifkan dulu lewat Data Menu untuk menguji) |
| 4 | Ketik "teh" di pencarian | Hanya Es Teh dan Teh Hangat yang tampil |
| 5 | Pilih chip "Minuman" | Hanya menu minuman |
| 6 | Tombol + / − pada baris | Jumlah berubah; saat 1 lalu −, baris terhapus |
| 7 | Ikon catatan → ketik "tanpa mie" | Catatan miring muncul di bawah nama item dan ikut ke nota |
| 8 | Ketuk "Diskon" → pilih % → isi 10 | Total berkurang 10% dari subtotal |
| 9 | Isi diskon nominal lebih besar dari total | Diskon otomatis dibatasi sebesar subtotal, total Rp0 |
| 10 | Toggle Makan di tempat / Bungkus | Pilihan tersimpan dan tercetak di nota |
| 11 | Tekan **Bayar** dengan keranjang kosong | Tombol nonaktif |
| 12 | Pembayaran → Tunai → "Uang pas" | Kembalian Rp0, tombol Selesaikan aktif |
| 13 | Isi uang 10.000 untuk total 12.000 | Baris "Uang kurang" merah, tombol Selesaikan nonaktif |
| 14 | Isi uang 20.000 untuk total 12.000 | Kembalian Rp8.000 hijau |
| 15 | Pilih QRIS | Tidak ada input uang; bayar otomatis = total |
| 16 | Selesaikan Transaksi | Layar Nota tampil dengan nomor `TRX-YYYYMMDD-001` |
| 17 | Tekan **Pesanan Baru** | Kembali ke Kasir dengan keranjang kosong |
| 18 | Buat transaksi kedua hari ini | Nomor naik menjadi `...-002` |
| 19 | Kembali ke Data Menu, coba hapus menu yang sudah dibeli | Ditolak: "sudah dipakai transaksi" |

## Aturan yang sudah diterapkan
- `total = subtotal − diskon`, `kembalian = bayar − total`.
- Tunai ditolak jika `bayar < total`; QRIS/Transfer otomatis `bayar = total`.
- Harga & nama menu **disalin** ke `detail_transaksi`, jadi ubah harga menu tidak mengubah riwayat.
- Nomor transaksi `TRX-YYYYMMDD-NNN`, urut per hari mulai 001, dibuat di dalam transaksi database.
- Diskon persen dihitung dari subtotal dan tidak pernah melebihi subtotal.

---

# Modul 4 — Riwayat Transaksi + Bottom Navigation

Setelah login sekarang ada **bottom navigation 4 tab**: Beranda, Kasir, Riwayat, Laporan.
(Beranda dan Laporan masih placeholder sampai modulnya dibuat.)

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Login | Bottom navigation 4 tab tampil |
| 2 | Pindah tab Kasir → Riwayat → Beranda | Isi tab tetap tersimpan (tidak reset) |
| 3 | Buat 2 transaksi di tab Kasir | — |
| 4 | Buka tab Riwayat | 2 transaksi hari ini tampil, terbaru di atas |
| 5 | Periksa kartu | Nomor, jam, jumlah item, total, chip metode & jenis |
| 6 | Lihat baris ringkasan | "2 transaksi" dan total masuk hijau |
| 7 | Ketuk kartu | Layar Detail: info waktu/metode/subtotal/total + item pesanan |
| 8 | Tekan **Cetak Ulang Nota** | Nota tampil lagi |
| 9 | Tekan **Batalkan Transaksi** tanpa isi alasan | Ditolak: "Alasan pembatalan wajib diisi" |
| 10 | Isi alasan → Batalkan | Banner merah "Transaksi dibatalkan: <alasan>", total dicoret |
| 11 | Kembali ke daftar | Kartu diberi label **Batal**, angka dicoret |
| 12 | Periksa ringkasan "Masuk" | Total transaksi batal **tidak** ikut dihitung |
| 13 | Tekan tombol tanggal → pilih kemarin | Daftar kosong (belum ada transaksi) |
| 14 | Tekan ikon kalender-hari-ini | Kembali ke hari ini |
| 15 | Ketik "001" di pencarian | Hanya transaksi bernomor ...-001 |
| 16 | Tarik daftar ke bawah | Data dimuat ulang |

---

# Perbaikan — Tombol "Selesaikan Transaksi" berputar terus

**Gejala:** di layar Pembayaran, menekan **Selesaikan Transaksi** memunculkan spinner
yang tidak pernah berhenti dan tidak pindah ke Nota.

**Penyebab:** `TransaksiRepository.simpan()` menjalankan nomor transaksi lewat
`nomorBerikutnya()` yang membuka koneksi `db` **di dalam** `db.transaction(...)`.
sqflite mengunci koneksi selama transaksi, jadi query itu menunggu dirinya sendiri
(deadlock) dan Future tidak pernah selesai.

**Perbaikan:** `nomorBerikutnya()` sekarang menerima parameter `pelaksana`
dan `simpan()` mengirim `txn` ke sana, sehingga semua query memakai koneksi
transaksi yang sama.

**Pencegahan:** ditambahkan `test/transaksi_simpan_test.dart` yang benar-benar
memanggil `simpan()` pada SQLite asli (sqflite_common_ffi) dengan batas waktu
10 detik, sehingga deadlock akan menggagalkan test, bukan menggantung.

**Tambahan kecil:** urutan riwayat sekarang `waktu DESC, id DESC` supaya
transaksi yang jamnya sama tetap urut dari yang terbaru.

## Tes ulang
1. Kasir → pilih menu → Bayar → pilih Tunai → **Selesaikan Transaksi**.
2. Dalam ±1 detik harus muncul layar **Nota** dengan nomor `TRX-...-001`.
3. Ulangi → nomor menjadi `...-002`, dan tab Riwayat menampilkan keduanya
   dengan transaksi terbaru di atas.

---

# Modul 5 — Pengeluaran

Buka dari **Beranda → Catat Pengeluaran**, atau nanti dari ikon titik tiga.

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Beranda → Catat Pengeluaran | Daftar kosong "Belum ada pengeluaran pada tanggal ini" |
| 2 | Dua kotak total di atas | Hari ini Rp0 dan bulan ini Rp0 |
| 3 | Tekan **+ Tambah** | Form: tanggal (default hari ini), kategori, keterangan, nominal |
| 4 | Simpan tanpa pilih kategori | Ditolak "Kategori wajib dipilih" |
| 5 | Simpan dengan nominal kosong/0 | Ditolak "Nominal harus lebih dari 0" |
| 6 | Isi: Bahan Baku, "beli mie 5 kg", nominal `50000` | Nominal otomatis jadi `50.000` |
| 7 | Simpan | Snackbar "Tersimpan", kartu muncul, total hari & bulan naik |
| 8 | Tambah lagi: Gas, nominal 25000 | Total hari = Rp75.000 |
| 9 | Ketuk kartu | Form mode Ubah dengan data terisi |
| 10 | Ubah nominal jadi 60000 → Simpan Perubahan | Total ikut berubah |
| 11 | Tekan ikon sampah pada kartu | Dialog konfirmasi, lalu terhapus |
| 12 | Tekan tombol tanggal → pilih tanggal lain | Daftar & total menyesuaikan tanggal itu |
| 13 | Ikon label di kanan atas | Layar Kategori Pengeluaran (5 kategori awal) |
| 14 | Tambah kategori "Sewa Tempat" | Muncul di daftar & di dropdown form |
| 15 | Tambah "sewa tempat" (huruf kecil) | Ditolak "sudah ada" |
| 16 | Hapus kategori yang sudah dipakai pengeluaran | Ditolak "masih dipakai N pengeluaran" |

## Aturan yang diterapkan
- Semua nominal integer rupiah, input berformat titik ribuan.
- Tanggal default hari ini, bisa diubah lewat date picker.
- Keterangan opsional (kosong disimpan sebagai NULL).
- Kategori yang masih dipakai tidak bisa dihapus.
- Total harian dihitung dari tanggal terpilih; total bulanan dari bulan tanggal terpilih.

---

# Modul 6 — Laporan & Grafik

Buka **tab Laporan** di bottom navigation.

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Buka tab Laporan | Periode default "Hari ini", ringkasan hari ini |
| 2 | Buat transaksi di tab Kasir, kembali ke Laporan | Pemasukan, jumlah transaksi, rata-rata ikut naik |
| 3 | Catat pengeluaran, kembali ke Laporan | Pengeluaran bertambah, Laba berkurang |
| 4 | Pilih chip **Bulan ini** | Angka mencakup seluruh bulan |
| 5 | Pilih **Rentang tanggal** | Muncul pemilih rentang; chip tetap terpilih |
| 6 | Pilih rentang di mana pengeluaran > pemasukan | Kartu berubah jadi **Rugi** berwarna merah |
| 7 | Batalkan satu transaksi di Riwayat, cek Laporan | Pemasukan & jumlah transaksi berkurang (batal tidak dihitung) |
| 8 | Lihat grafik | Batang hijau (masuk) & merah (keluar) per hari |
| 9 | Ketuk batang | Tooltip menampilkan tanggal dan nominal |
| 10 | Tabel **Penjualan per Menu** | Urut porsi terbanyak, ada porsi & total |
| 11 | Tabel **Pengeluaran per Kategori** | Urut total terbesar |
| 12 | Pilih periode tanpa data | Tabel menampilkan pesan kosong, angka Rp0 |

## Aturan yang diterapkan
- **Laba = pemasukan (transaksi selesai) − pengeluaran**, pada periode yang sama.
- Transaksi **batal tidak dihitung** di pemasukan, jumlah transaksi, maupun menu terlaris.
- Rata-rata per transaksi = pemasukan ÷ jumlah transaksi, **tidak membagi nol**.
- Grafik mengisi hari tanpa transaksi dengan nilai 0 sehingga sumbu waktu tetap utuh.
- Nominal rupiah integer; sumbu Y diringkas (rb / jt) agar muat di layar kecil.

---

# Modul 7 — Dashboard (tab Beranda)

Tab **Beranda** sekarang berisi dashboard sungguhan.

## Daftar tes manual
| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Login | Tab Beranda menampilkan nama warung + tanggal panjang |
| 2 | Tanpa transaksi | Semua angka Rp0, "Belum ada penjualan hari ini" |
| 3 | Buat transaksi di tab Kasir, kembali ke Beranda | Pemasukan hari ini naik, laba ikut naik |
| 4 | Catat pengeluaran lewat tombol **Catat Pengeluaran** | Kembali ke Beranda, pengeluaran & laba ikut berubah |
| 5 | Cek kartu Laba hari ini | Warna Primary, angka besar |
| 6 | Cek kartu Ringkasan bulan ini | Tiga baris: pemasukan, pengeluaran, laba/rugi |
| 7 | Cek grafik 7 hari | Selalu 7 batang; hari tanpa transaksi bernilai 0 |
| 8 | Ketuk batang grafik | Tooltip tanggal + nominal |
| 9 | Cek Menu terlaris hari ini | Maksimal 3 teratas dengan jumlah porsi |
| 10 | Tekan **Mulai Kasir** | Masuk layar Kasir; setelah kembali data diperbarui |
| 11 | Ikon menu (kanan atas) | Buka Data Menu |
| 12 | Tarik layar ke bawah | Data dimuat ulang |

## Aturan yang diterapkan
- Laba hari ini = pemasukan hari ini − pengeluaran hari ini.
- Transaksi batal tidak dihitung (memakai perhitungan Laporan yang sama).
- Data dimuat ulang otomatis setelah kembali dari Kasir/Pengeluaran.
- Dashboard memakai ulang `LaporanRepository`, tidak menduplikasi logika hitung.

---

# Modul 8 — PDF, Pengaturan, dan Backup

## A. Nota PDF
1. Selesaikan transaksi → layar **Nota**.
2. Tekan **Simpan PDF** → pratinjau/cetak sistem terbuka (bisa disimpan ke file).
3. Tekan **Bagikan** → dialog berbagi Android (WhatsApp, Drive, dll).
4. Nama file: `nota_TRX-YYYYMMDD-NNN.pdf`.

## B. Laporan PDF
1. Tab **Laporan** → pilih periode.
2. Di bagian bawah tekan **Simpan PDF** atau **Bagikan**.
3. Isi PDF: ringkasan (pemasukan, pengeluaran, laba/rugi, jumlah transaksi,
   rata-rata, jumlah porsi), tabel menu terlaris, tabel pengeluaran per kategori.

## C. Pengaturan
Buka dari **Beranda → ikon roda gigi** (kanan atas).

| No | Langkah | Hasil yang diharapkan |
|---|---|---|
| 1 | Profil Warung → ubah nama "Warung Mie Ayam Pak Umar" | Nama di header Beranda & struk nota ikut berubah |
| 2 | Kosongkan nama lalu Simpan | Ditolak "Nama warung wajib diisi" |
| 3 | Ubah PIN → masukkan PIN lama salah | Ditolak "PIN salah" |
| 4 | Ubah PIN dengan benar | PIN baru berlaku saat aplikasi dikunci |
| 5 | Kategori Pengeluaran | Masuk layar kelola kategori |
| 6 | **Cadangkan Data** | Dialog path file backup JSON + tombol Bagikan |
| 7 | **Pulihkan Data** → pilih file backup | Konfirmasi, lalu "N baris data dipulihkan" |
| 8 | Pilih file bukan backup | Ditolak "File backup tidak valid" |
| 9 | Tentang Aplikasi | Dialog nama, versi 1.0.0, deskripsi |
| 10 | Kunci Aplikasi | Kembali ke layar PIN |

## Aturan yang diterapkan
- Backup menyimpan 6 tabel (kategori_menu, menu, kategori_pengeluaran,
  pengeluaran, transaksi, detail_transaksi) ke JSON ber-indent.
- Pulihkan **mengganti** seluruh data dalam satu transaksi database;
  jika file rusak, data lama tidak berubah.
- Pulihkan dua kali tidak menggandakan data.
- Profil warung disimpan di SharedPreferences (bukan database).
- PDF nota memakai ukuran kertas struk (roll 80mm); laporan memakai A4.

---

# Perbaikan — Tombol "Pesanan Baru" membuat aplikasi terkunci di Kasir

**Gejala:** setelah transaksi, menekan **Pesanan Baru** di layar Nota masuk ke Kasir,
tetapi bottom navigation hilang dan tidak bisa kembali ke Beranda/Riwayat/Laporan.

**Penyebab:** tombol memakai
`Navigator.pushAndRemoveUntil(MaterialPageRoute(KasirScreen), (route) => false)`.
Predikat `false` menghapus **seluruh** route, termasuk `HomeScreen` yang memegang
bottom navigation. Yang tersisa hanya `KasirScreen` tanpa jalan kembali.

**Perbaikan:**
1. Ditambahkan `NavigationProvider` sebagai sumber kebenaran tab aktif.
   `HomeScreen` sekarang stateless dan membaca tab dari provider itu.
2. Tombol **Pesanan Baru** memanggil
   `Navigator.popUntil((r) => r.isFirst)` lalu `pindahTab(tabKasir)` —
   kembali ke kerangka utama tanpa membuangnya.
3. Tombol **Mulai Kasir** di Beranda juga memakai `pindahTab(tabKasir)`,
   tidak lagi menumpuk `KasirScreen` baru di atas `HomeScreen`.

## Tes ulang
1. Kasir → pilih menu → Bayar → Selesaikan Transaksi → layar Nota.
2. Tekan **Pesanan Baru**.
3. Harus mendarat di tab **Kasir** dengan **bottom navigation terlihat**.
4. Pindah ke Beranda, Riwayat, Laporan — semuanya harus bisa.
5. Dari Beranda tekan **Mulai Kasir** → pindah tab, dan tombol back
   tidak menumpuk layar Kasir kedua.

---

# Perbaikan lanjutan — "Pesanan Baru" dan panel Kasir meluber

## 1. Bug sebenarnya di tombol Pesanan Baru
Penyebab utama sudah diperbaiki di putaran sebelumnya
(`pushAndRemoveUntil(..., false)` membuang `HomeScreen`).
Sekarang dibuktikan dengan **widget test yang memakai `HomeScreen` dan
`NotaScreen` asli**, di tiga ukuran layar HP:

| Ukuran | Hasil |
|---|---|
| 320 x 640 | kembali ke kerangka, bottom nav ada |
| 360 x 800 | kembali ke kerangka, bottom nav ada |
| 412 x 915 | kembali ke kerangka, bottom nav ada |

Test juga memastikan `NotaScreen` benar-benar hilang dari tree
(`findsNothing`), bukan sekadar tertutup, dan tombol yang sama bekerja
saat Nota dibuka dari tab **Riwayat** maupun **Kasir**.

## 2. Bug tambahan yang ikut ditemukan: panel Kasir meluber
`KeadaanKosong` (tampilan "Belum ada pesanan") memakai `Center` + `Column`
tanpa scroll. Di layar Kasir dua panel, area pesanan bisa tingginya hanya
~75 px setelah header dan ringkasan, sehingga muncul
**RenderFlex overflow 73 px** — isi terpotong dan tampilan rusak.

Perbaikan: `KeadaanKosong` sekarang memakai `LayoutBuilder` +
`SingleChildScrollView`, mengecilkan ikon saat ruang pendek, dan menangani
tinggi tak terbatas (saat dipakai di dalam `ListView`) agar tidak error.

## Catatan untuk pengujian sendiri
Widget test berjalan di zona waktu palsu (FakeAsync). `sqflite` mengirim
hasil query lewat port yang di-poll timer asli, sehingga `await` database
akan **menggantung** bila dipanggil di dalam `testWidgets`. Karena itu
test navigasi membuat objek data langsung tanpa menyentuh SQLite.
