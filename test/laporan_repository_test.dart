import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';
import 'package:kasir_mie_ayam/data/models/pengeluaran.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/data/repositories/laporan_repository.dart';
import 'package:kasir_mie_ayam/data/repositories/pengeluaran_repository.dart';
import 'package:kasir_mie_ayam/data/repositories/transaksi_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji perhitungan laba rugi pada SQLite sungguhan.
void main() {
  late Directory folder;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasir_laporan');
    await databaseFactory.setDatabasesPath(folder.path);
    await DatabaseHelper.instance.tutup();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folder.delete(recursive: true);
  });

  Transaksi trx(int total, {DateTime? waktu}) => Transaksi(
        nomor: '',
        waktu: waktu ?? DateTime(2026, 11, 30, 12),
        jenisPesanan: 'makan_di_tempat',
        subtotal: total,
        total: total,
        bayar: total,
        kembalian: 0,
        metodeBayar: 'tunai',
      );

  DetailTransaksi item(String nama, int harga, int jumlah) => DetailTransaksi(
        transaksiId: 0,
        menuId: 1,
        namaMenu: nama,
        hargaSatuan: harga,
        jumlah: jumlah,
        subtotal: harga * jumlah,
      );

  test('laba = pemasukan - pengeluaran, transaksi batal tidak dihitung',
      () async {
    final transaksiRepo = TransaksiRepository();
    final pengeluaranRepo = PengeluaranRepository();
    final laporanRepo = LaporanRepository();

    // Dua transaksi selesai: 12.000 dan 8.000.
    await transaksiRepo.simpan(
      trx(12000),
      [item('Mie Ayam', 12000, 1)],
    );
    await transaksiRepo.simpan(
      trx(8000),
      [item('Es Teh', 4000, 2)],
    );

    // Satu transaksi yang kemudian dibatalkan (tidak boleh dihitung).
    final batal = await transaksiRepo.simpan(
      trx(50000),
      [item('Mie Ayam', 12000, 4)],
    );
    await transaksiRepo.batalkan(batal.id, 'Salah input');

    // Pengeluaran 5.000.
    final kategori = await pengeluaranRepo.semuaKategori();
    await pengeluaranRepo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 9),
      kategoriId: kategori.first.id,
      jumlah: 5000,
    ));

    final ringkasan = await laporanRepo.ringkasan(
      DateTime(2026, 11, 30),
      DateTime(2026, 11, 30),
    );

    expect(ringkasan.pemasukan, 20000);
    expect(ringkasan.pengeluaran, 5000);
    expect(ringkasan.laba, 15000);
    expect(ringkasan.jumlahTransaksi, 2);
    expect(ringkasan.jumlahPorsi, 3); // 1 mie + 2 es teh, transaksi batal tidak ikut
    expect(ringkasan.rataRataPerTransaksi, 10000);

    // Menu terlaris: Es Teh (2 porsi) di atas Mie Ayam (1 porsi).
    expect(ringkasan.menuTerlaris.length, 2);
    expect(ringkasan.menuTerlaris.first.namaMenu, 'Es Teh');
    expect(ringkasan.menuTerlaris.first.porsi, 2);

    expect(ringkasan.pengeluaranPerKategori.length, 1);
    expect(ringkasan.pengeluaranPerKategori.first.total, 5000);
  });

  test('rentang tanggal menyaring data di luar periode', () async {
    final transaksiRepo = TransaksiRepository();
    final laporanRepo = LaporanRepository();

    await transaksiRepo.simpan(
      trx(10000, waktu: DateTime(2026, 11, 1, 10)),
      [item('Mie Ayam', 10000, 1)],
    );
    await transaksiRepo.simpan(
      trx(30000, waktu: DateTime(2026, 11, 15, 10)),
      [item('Mie Ayam', 10000, 3)],
    );
    await transaksiRepo.simpan(
      trx(20000, waktu: DateTime(2026, 12, 1, 10)),
      [item('Mie Ayam', 10000, 2)],
    );

    final november = await laporanRepo.ringkasan(
      DateTime(2026, 11, 1),
      DateTime(2026, 11, 30),
    );
    expect(november.pemasukan, 40000);
    expect(november.jumlahTransaksi, 2);

    final duaPekan = await laporanRepo.ringkasan(
      DateTime(2026, 11, 10),
      DateTime(2026, 11, 20),
    );
    expect(duaPekan.pemasukan, 30000);
    expect(duaPekan.jumlahTransaksi, 1);
  });

  test('periode kosong menghasilkan nol dan rata-rata aman', () async {
    final laporanRepo = LaporanRepository();
    final ringkasan = await laporanRepo.ringkasan(
      DateTime(2020, 1, 1),
      DateTime(2020, 1, 2),
    );

    expect(ringkasan.pemasukan, 0);
    expect(ringkasan.pengeluaran, 0);
    expect(ringkasan.laba, 0);
    expect(ringkasan.jumlahTransaksi, 0);
    expect(ringkasan.rataRataPerTransaksi, 0); // tidak dibagi nol
    expect(ringkasan.menuTerlaris, isEmpty);
  });

  test('rugi bernilai negatif saat pengeluaran lebih besar', () async {
    final pengeluaranRepo = PengeluaranRepository();
    final laporanRepo = LaporanRepository();
    final kategori = await pengeluaranRepo.semuaKategori();

    await pengeluaranRepo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 9),
      kategoriId: kategori.first.id,
      jumlah: 100000,
    ));

    final ringkasan = await laporanRepo.ringkasan(
      DateTime(2026, 11, 30),
      DateTime(2026, 11, 30),
    );
    expect(ringkasan.laba, -100000);
  });

  test('grafik rentang mengisi hari kosong dengan nol', () async {
    final transaksiRepo = TransaksiRepository();
    final laporanRepo = LaporanRepository();

    await transaksiRepo.simpan(
      trx(25000, waktu: DateTime(2026, 11, 2, 10)),
      [item('Mie Ayam', 25000, 1)],
    );

    final data = await laporanRepo.harianPadaRentang(
      DateTime(2026, 11, 1),
      DateTime(2026, 11, 5),
    );

    expect(data.length, 5);
    expect(data[0].pemasukan, 0); // 1 Nov kosong
    expect(data[1].pemasukan, 25000); // 2 Nov ada transaksi
    expect(data[2].pemasukan, 0);
    expect(data.last.tanggal.day, 5);
  });

  test('grafik harian terakhir selalu berisi N hari', () async {
    final laporanRepo = LaporanRepository();
    final data = await laporanRepo.harianTerakhir(7);

    expect(data.length, 7);
    // Hari terakhir adalah hari ini.
    final hariIni = DateTime.now();
    final terakhir = data.last.tanggal;
    expect(terakhir.year, hariIni.year);
    expect(terakhir.month, hariIni.month);
    expect(terakhir.day, hariIni.day);
  });
}
