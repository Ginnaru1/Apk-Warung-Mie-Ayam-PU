import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/data/repositories/laporan_repository.dart';
import 'package:kasir_mie_ayam/data/repositories/transaksi_repository.dart';
import 'package:kasir_mie_ayam/providers/dashboard_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji data Dashboard memakai SQLite sungguhan.
void main() {
  late Directory folder;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasir_dashboard');
    await databaseFactory.setDatabasesPath(folder.path);
    await DatabaseHelper.instance.tutup();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folder.delete(recursive: true);
  });

  test('dashboard memuat hari ini, bulan ini, dan 7 titik grafik', () async {
    final provider = DashboardProvider();
    await provider.muat();

    expect(provider.galat, isNull);
    expect(provider.hariIni.pemasukan, 0);
    expect(provider.bulanIni.pemasukan, 0);
    expect(provider.grafik.length, 7);
  });

  test('transaksi hari ini langsung terlihat di dashboard', () async {
    final repo = TransaksiRepository();
    final sekarang = DateTime.now();

    await repo.simpan(
      Transaksi(
        nomor: '',
        waktu: sekarang,
        jenisPesanan: 'bungkus',
        subtotal: 15000,
        total: 15000,
        bayar: 20000,
        kembalian: 5000,
        metodeBayar: 'tunai',
      ),
      [
        const DetailTransaksi(
          transaksiId: 0,
          menuId: 1,
          namaMenu: 'Mie Ayam',
          hargaSatuan: 15000,
          jumlah: 1,
          subtotal: 15000,
        ),
      ],
    );

    final provider = DashboardProvider();
    await provider.muat();

    expect(provider.hariIni.pemasukan, 15000);
    expect(provider.hariIni.jumlahTransaksi, 1);
    expect(provider.hariIni.menuTerlaris.first.namaMenu, 'Mie Ayam');
    expect(provider.hariIni.menuTerlaris.first.porsi, 1);

    // Titik grafik terakhir (hari ini) berisi pemasukan tersebut.
    expect(provider.grafik.last.pemasukan, 15000);
  });

  test('laba hari ini = pemasukan - pengeluaran', () async {
    final repo = TransaksiRepository();
    await repo.simpan(
      Transaksi(
        nomor: '',
        waktu: DateTime.now(),
        jenisPesanan: 'makan_di_tempat',
        subtotal: 30000,
        total: 30000,
        bayar: 30000,
        kembalian: 0,
        metodeBayar: 'tunai',
      ),
      const [],
    );

    final laporan = LaporanRepository();
    final hariIni = await laporan.ringkasan(DateTime.now(), DateTime.now());
    expect(hariIni.laba, 30000);
  });
}
