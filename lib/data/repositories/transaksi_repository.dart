import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/detail_transaksi.dart';
import '../models/riwayat_item.dart';
import '../models/transaksi.dart';

/// Hasil simpan transaksi: id dan nomor transaksi.
class HasilSimpanTransaksi {
  final int id;
  final String nomor;

  const HasilSimpanTransaksi({required this.id, required this.nomor});
}

/// Akses data tabel `transaksi` dan `detail_transaksi`.
class TransaksiRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  /// Nomor transaksi berikutnya untuk tanggal tertentu: TRX-YYYYMMDD-NNN.
  /// NNN dihitung dari jumlah transaksi pada hari itu, mulai 001.
  ///
  /// [pelaksana] harus diisi `txn` saat dipanggil dari dalam transaksi
  /// database; memakai `db` di dalam transaksi akan membuat deadlock.
  Future<String> nomorBerikutnya(
    DateTime tanggal, {
    DatabaseExecutor? pelaksana,
  }) async {
    final db = pelaksana ?? await _db;
    final awalHari = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final akhirHari = awalHari.add(const Duration(days: 1));

    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM transaksi '
      'WHERE waktu >= ? AND waktu < ?',
      [awalHari.toIso8601String(), akhirHari.toIso8601String()],
    );
    final urutan = (Sqflite.firstIntValue(hasil) ?? 0) + 1;

    final y = tanggal.year.toString().padLeft(4, '0');
    final m = tanggal.month.toString().padLeft(2, '0');
    final d = tanggal.day.toString().padLeft(2, '0');
    final nnn = urutan.toString().padLeft(3, '0');
    return 'TRX-$y$m$d-$nnn';
  }

  /// Simpan transaksi beserta detailnya dalam satu transaksi database.
  Future<HasilSimpanTransaksi> simpan(
    Transaksi transaksi,
    List<DetailTransaksi> detail,
  ) async {
    final db = await _db;

    return db.transaction((txn) async {
      // Nomor dibuat di dalam transaksi supaya tidak bentrok.
      // Wajib memakai txn, bukan db (lihat nomorBerikutnya).
      final nomor = await nomorBerikutnya(
        transaksi.waktu,
        pelaksana: txn,
      );
      final id = await txn.insert(
        'transaksi',
        transaksi.copyWith(nomor: nomor).toMap(),
      );

      for (final item in detail) {
        await txn.insert(
          'detail_transaksi',
          item.copyWith(transaksiId: id).toMap(),
        );
      }

      return HasilSimpanTransaksi(id: id, nomor: nomor);
    });
  }

  /// Transaksi pada satu tanggal, terbaru di atas.
  Future<List<Transaksi>> perTanggal(DateTime tanggal) async {
    final db = await _db;
    final awal = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final akhir = awal.add(const Duration(days: 1));
    final rows = await db.query(
      'transaksi',
      where: 'waktu >= ? AND waktu < ?',
      whereArgs: [awal.toIso8601String(), akhir.toIso8601String()],
      orderBy: 'waktu DESC, id DESC',
    );
    return rows.map(Transaksi.fromMap).toList();
  }

  /// Transaksi pada satu tanggal beserta jumlah porsi itemnya.
  /// Satu query dengan subquery SUM agar daftar tetap ringan.
  Future<List<RiwayatItem>> perTanggalDenganJumlah(DateTime tanggal) async {
    final db = await _db;
    final awal = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final akhir = awal.add(const Duration(days: 1));

    final rows = await db.rawQuery(
      '''
      SELECT t.*,
             COALESCE((
               SELECT SUM(d.jumlah) FROM detail_transaksi d
               WHERE d.transaksi_id = t.id
             ), 0) AS jumlah_item
      FROM transaksi t
      WHERE t.waktu >= ? AND t.waktu < ?
      ORDER BY t.waktu DESC, t.id DESC
      ''',
      [awal.toIso8601String(), akhir.toIso8601String()],
    );

    return [
      for (final row in rows)
        RiwayatItem(
          transaksi: Transaksi.fromMap(row),
          jumlahItem: (row['jumlah_item'] as int?) ?? 0,
        ),
    ];
  }

  Future<Transaksi?> cariById(int id) async {
    final db = await _db;
    final rows = await db.query(
      'transaksi',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Transaksi.fromMap(rows.first);
  }

  Future<List<DetailTransaksi>> detail(int transaksiId) async {
    final db = await _db;
    final rows = await db.query(
      'detail_transaksi',
      where: 'transaksi_id = ?',
      whereArgs: [transaksiId],
      orderBy: 'id ASC',
    );
    return rows.map(DetailTransaksi.fromMap).toList();
  }

  /// Batalkan transaksi: status jadi 'batal', alasan disimpan.
  /// Transaksi batal tidak dihitung di laporan.
  Future<void> batalkan(int id, String alasan) async {
    final db = await _db;
    await db.update(
      'transaksi',
      {'status': 'batal', 'alasan_batal': alasan},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
