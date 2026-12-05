import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/kategori_pengeluaran.dart';
import '../models/pengeluaran.dart';

/// Akses data tabel `pengeluaran` dan `kategori_pengeluaran`.
class PengeluaranRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  // ---------------------------------------------------------------------
  // Pengeluaran
  // ---------------------------------------------------------------------

  /// Pengeluaran pada satu tanggal, terbaru di atas.
  Future<List<Pengeluaran>> perTanggal(DateTime tanggal) async {
    final db = await _db;
    final awal = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final akhir = awal.add(const Duration(days: 1));
    final rows = await db.query(
      'pengeluaran',
      where: 'tanggal >= ? AND tanggal < ?',
      whereArgs: [awal.toIso8601String(), akhir.toIso8601String()],
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Pengeluaran.fromMap).toList();
  }

  /// Pengeluaran dalam satu bulan, terbaru di atas.
  Future<List<Pengeluaran>> perBulan(DateTime bulan) async {
    final db = await _db;
    final awal = DateTime(bulan.year, bulan.month, 1);
    final akhir = DateTime(bulan.year, bulan.month + 1, 1);
    final rows = await db.query(
      'pengeluaran',
      where: 'tanggal >= ? AND tanggal < ?',
      whereArgs: [awal.toIso8601String(), akhir.toIso8601String()],
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Pengeluaran.fromMap).toList();
  }

  /// Pengeluaran pada rentang tanggal (dipakai laporan).
  Future<List<Pengeluaran>> padaRentang(DateTime dari, DateTime sampai) async {
    final db = await _db;
    final akhir = DateTime(sampai.year, sampai.month, sampai.day)
        .add(const Duration(days: 1));
    final rows = await db.query(
      'pengeluaran',
      where: 'tanggal >= ? AND tanggal < ?',
      whereArgs: [dari.toIso8601String(), akhir.toIso8601String()],
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Pengeluaran.fromMap).toList();
  }

  Future<int> tambah(Pengeluaran pengeluaran) async {
    final db = await _db;
    return db.insert('pengeluaran', pengeluaran.toMap());
  }

  Future<void> ubah(Pengeluaran pengeluaran) async {
    final db = await _db;
    await db.update(
      'pengeluaran',
      pengeluaran.toMap(),
      where: 'id = ?',
      whereArgs: [pengeluaran.id],
    );
  }

  Future<void> hapus(int id) async {
    final db = await _db;
    await db.delete('pengeluaran', where: 'id = ?', whereArgs: [id]);
  }

  /// Total pengeluaran pada satu tanggal.
  Future<int> totalTanggal(DateTime tanggal) async {
    final db = await _db;
    final awal = DateTime(tanggal.year, tanggal.month, tanggal.day);
    final akhir = awal.add(const Duration(days: 1));
    final hasil = await db.rawQuery(
      'SELECT COALESCE(SUM(jumlah), 0) AS total FROM pengeluaran '
      'WHERE tanggal >= ? AND tanggal < ?',
      [awal.toIso8601String(), akhir.toIso8601String()],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  // ---------------------------------------------------------------------
  // Kategori pengeluaran
  // ---------------------------------------------------------------------

  Future<List<KategoriPengeluaran>> semuaKategori() async {
    final db = await _db;
    final rows = await db.query('kategori_pengeluaran', orderBy: 'nama ASC');
    return rows.map(KategoriPengeluaran.fromMap).toList();
  }

  Future<int> tambahKategori(String nama) async {
    final db = await _db;
    return db.insert('kategori_pengeluaran', {'nama': nama.trim()});
  }

  Future<void> ubahKategori(KategoriPengeluaran kategori) async {
    final db = await _db;
    await db.update(
      'kategori_pengeluaran',
      kategori.toMap(),
      where: 'id = ?',
      whereArgs: [kategori.id],
    );
  }

  Future<void> hapusKategori(int id) async {
    final db = await _db;
    await db.delete('kategori_pengeluaran', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah pengeluaran yang masih memakai kategori ini.
  Future<int> jumlahDipakaiKategori(int kategoriId) async {
    final db = await _db;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM pengeluaran WHERE kategori_id = ?',
      [kategoriId],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Apakah nama kategori sudah dipakai (abaikan huruf besar/kecil).
  Future<bool> namaKategoriSudahAda(String nama, {int? kecualiId}) async {
    final db = await _db;
    final hasil = await db.query(
      'kategori_pengeluaran',
      columns: ['id'],
      where: kecualiId == null
          ? 'LOWER(nama) = LOWER(?)'
          : 'LOWER(nama) = LOWER(?) AND id != ?',
      whereArgs: kecualiId == null ? [nama] : [nama, kecualiId],
      limit: 1,
    );
    return hasil.isNotEmpty;
  }
}
