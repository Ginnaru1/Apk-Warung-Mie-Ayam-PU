/// Satu titik data grafik: tanggal + pemasukan + pengeluaran.
typedef TitikHarian = ({DateTime tanggal, int pemasukan, int pengeluaran});

/// Periode laporan yang bisa dipilih di layar Laporan.
enum PeriodeLaporan { hariIni, bulanIni, rentang }

/// Satu baris penjualan per menu (menu terlaris).
class PenjualanMenu {
  final String namaMenu;
  final int porsi;
  final int total;

  const PenjualanMenu({
    required this.namaMenu,
    required this.porsi,
    required this.total,
  });
}

/// Satu baris pengeluaran per kategori.
class PengeluaranKategori {
  final String namaKategori;
  final int total;

  const PengeluaranKategori({required this.namaKategori, required this.total});
}

/// Ringkasan laba rugi satu periode.
class RingkasanLaporan {
  final int pemasukan;
  final int pengeluaran;
  final int jumlahTransaksi;
  final int jumlahPorsi;
  final List<PenjualanMenu> menuTerlaris;
  final List<PengeluaranKategori> pengeluaranPerKategori;

  const RingkasanLaporan({
    required this.pemasukan,
    required this.pengeluaran,
    required this.jumlahTransaksi,
    required this.jumlahPorsi,
    required this.menuTerlaris,
    required this.pengeluaranPerKategori,
  });

  /// Laba = pemasukan - pengeluaran.
  int get laba => pemasukan - pengeluaran;

  /// Rata-rata nilai per transaksi (0 jika tidak ada transaksi).
  int get rataRataPerTransaksi =>
      jumlahTransaksi == 0 ? 0 : pemasukan ~/ jumlahTransaksi;

  static const RingkasanLaporan kosong = RingkasanLaporan(
    pemasukan: 0,
    pengeluaran: 0,
    jumlahTransaksi: 0,
    jumlahPorsi: 0,
    menuTerlaris: [],
    pengeluaranPerKategori: [],
  );
}
