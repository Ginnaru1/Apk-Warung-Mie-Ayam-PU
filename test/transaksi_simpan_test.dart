import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/data/repositories/transaksi_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji alur simpan transaksi memakai SQLite sungguhan (in-memory).
/// Test ini pernah menangkap bug deadlock: nomor transaksi dihitung
/// dengan koneksi `db` di dalam `db.transaction`, sehingga menunggu
/// dirinya sendiri dan proses simpan tidak pernah selesai.
void main() {
  late Directory folderSementara;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // Arahkan folder database ke folder sementara agar setiap test bersih.
    folderSementara = await Directory.systemTemp.createTemp('kasir_test');
    await databaseFactory.setDatabasesPath(folderSementara.path);
    // Paksa DatabaseHelper membuka ulang database baru.
    await DatabaseHelper.instance.tutup();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folderSementara.delete(recursive: true);
  });

  Transaksi contohTransaksi(int total) {
    return Transaksi(
      nomor: '',
      waktu: DateTime(2026, 11, 30, 12),
      jenisPesanan: 'makan_di_tempat',
      subtotal: total,
      total: total,
      bayar: total,
      kembalian: 0,
      metodeBayar: 'tunai',
    );
  }

  test('simpan transaksi selesai dan nomor berurutan per hari', () async {
    final repo = TransaksiRepository();

    // Batas waktu: jika deadlock seperti bug lama, test gagal, bukan menggantung.
    final pertama = await repo
        .simpan(contohTransaksi(12000), [
          const DetailTransaksi(
            transaksiId: 0,
            menuId: 1,
            namaMenu: 'Mie Ayam',
            hargaSatuan: 12000,
            jumlah: 1,
            subtotal: 12000,
          ),
        ])
        .timeout(const Duration(seconds: 10));

    expect(pertama.nomor, 'TRX-20261130-001');
    expect(pertama.id, greaterThan(0));

    final kedua = await repo
        .simpan(contohTransaksi(8000), [
          const DetailTransaksi(
            transaksiId: 0,
            menuId: 6,
            namaMenu: 'Es Teh',
            hargaSatuan: 4000,
            jumlah: 2,
            subtotal: 8000,
          ),
        ])
        .timeout(const Duration(seconds: 10));

    expect(kedua.nomor, 'TRX-20261130-002');

    // Detail tersimpan dengan transaksi_id yang benar.
    final detail = await repo.detail(kedua.id);
    expect(detail.length, 1);
    expect(detail.first.transaksiId, kedua.id);
    expect(detail.first.namaMenu, 'Es Teh');

    // Riwayat hari itu memuat dua transaksi beserta jumlah porsinya.
    final riwayat = await repo.perTanggalDenganJumlah(DateTime(2026, 11, 30));
    expect(riwayat.length, 2);
    // Urutan pasti: transaksi terakhir (id besar) di atas walau jam sama.
    expect(riwayat.first.transaksi.id, kedua.id);
    expect(riwayat.first.jumlahItem, 2);
  });

  test('transaksi batal tidak dihitung sebagai pemasukan selesai', () async {
    final repo = TransaksiRepository();
    final hasil = await repo
        .simpan(contohTransaksi(15000), const [])
        .timeout(const Duration(seconds: 10));

    await repo.batalkan(hasil.id, 'Salah input');

    final transaksi = await repo.cariById(hasil.id);
    expect(transaksi!.dibatalkan, isTrue);
    expect(transaksi.alasanBatal, 'Salah input');
  });
}
