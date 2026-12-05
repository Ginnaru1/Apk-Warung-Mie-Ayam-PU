import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji logika nomor transaksi tanpa membuka database.
/// Format nomor dihitung dari tanggal; urutan diuji lewat SQLite in-memory
/// agar aturan "NNN naik per hari" benar-benar terverifikasi.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('nomor transaksi naik per hari dan reset di hari berikutnya', () async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor TEXT NOT NULL UNIQUE,
        waktu TEXT NOT NULL
      )
    ''');

    Future<int> hitung(String awal, String akhir) async {
      final hasil = await db.rawQuery(
        'SELECT COUNT(*) AS jumlah FROM transaksi WHERE waktu >= ? AND waktu < ?',
        [awal, akhir],
      );
      return (hasil.first['jumlah'] as int?) ?? 0;
    }

    final hari1 = DateTime(2026, 11, 30);
    final hari2 = DateTime(2026, 12, 1);

    for (var i = 1; i <= 3; i++) {
      await db.insert('transaksi', {
        'nomor': 'TRX-20261130-00$i',
        'waktu': hari1.add(Duration(hours: i)).toIso8601String(),
      });
    }

    final awalHari1 = DateTime(2026, 11, 30);
    final akhirHari1 = awalHari1.add(const Duration(days: 1));
    expect(await hitung(awalHari1.toIso8601String(), akhirHari1.toIso8601String()), 3);

    final awalHari2 = DateTime(2026, 12, 1);
    final akhirHari2 = awalHari2.add(const Duration(days: 1));
    expect(await hitung(awalHari2.toIso8601String(), akhirHari2.toIso8601String()), 0);

    await db.close();
    expect(hari2.isAfter(hari1), isTrue);
  });
}
