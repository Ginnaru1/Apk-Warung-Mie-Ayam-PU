import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/laporan.dart';

void main() {
  test('laba dihitung dari pemasukan dikurangi pengeluaran', () {
    const ringkasan = RingkasanLaporan(
      pemasukan: 150000,
      pengeluaran: 40000,
      jumlahTransaksi: 5,
      jumlahPorsi: 12,
      menuTerlaris: [],
      pengeluaranPerKategori: [],
    );

    expect(ringkasan.laba, 110000);
    expect(ringkasan.rataRataPerTransaksi, 30000);
  });

  test('rugi bernilai negatif', () {
    const ringkasan = RingkasanLaporan(
      pemasukan: 20000,
      pengeluaran: 75000,
      jumlahTransaksi: 2,
      jumlahPorsi: 3,
      menuTerlaris: [],
      pengeluaranPerKategori: [],
    );
    expect(ringkasan.laba, -55000);
  });

  test('tanpa transaksi tidak membagi nol', () {
    expect(RingkasanLaporan.kosong.rataRataPerTransaksi, 0);
    expect(RingkasanLaporan.kosong.laba, 0);
  });

  test('pembulatan rata-rata ke bawah (integer rupiah)', () {
    const ringkasan = RingkasanLaporan(
      pemasukan: 10000,
      pengeluaran: 0,
      jumlahTransaksi: 3,
      jumlahPorsi: 3,
      menuTerlaris: [],
      pengeluaranPerKategori: [],
    );
    // 10000 / 3 = 3333.33 -> 3333
    expect(ringkasan.rataRataPerTransaksi, 3333);
  });
}
