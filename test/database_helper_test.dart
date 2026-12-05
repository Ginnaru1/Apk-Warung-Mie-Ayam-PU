import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Memastikan skema database dan data awal (seed) sesuai KONTEKS_PROYEK.md.
void main() {
  late Directory folder;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasir_db');
    await databaseFactory.setDatabasesPath(folder.path);
    await DatabaseHelper.instance.tutup();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folder.delete(recursive: true);
  });

  test('semua tabel dibuat', () async {
    final db = await DatabaseHelper.instance.database;
    final tabel = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    final nama = tabel.map((r) => r['name'] as String).toList();

    expect(
      nama,
      containsAll([
        'kategori_menu',
        'menu',
        'transaksi',
        'detail_transaksi',
        'kategori_pengeluaran',
        'pengeluaran',
      ]),
    );
  });

  test('seed berisi 7 menu, 3 kategori menu, 5 kategori pengeluaran', () async {
    final db = await DatabaseHelper.instance.database;

    expect((await db.query('menu')).length, 7);
    expect((await db.query('kategori_menu')).length, 3);
    expect((await db.query('kategori_pengeluaran')).length, 5);

    final mie = await db.query('menu', where: "nama = 'Mie Ayam'");
    expect(mie.length, 1);
    expect(mie.first['harga'], 12000);
    expect(mie.first['aktif'], 1);
  });

  test('harga menu tersimpan sebagai integer', () async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('menu');
    for (final row in rows) {
      expect(row['harga'], isA<int>());
      expect(row['harga'] as int, greaterThan(0));
    }
  });
}
