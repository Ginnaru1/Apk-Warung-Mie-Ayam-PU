import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/kategori_menu.dart';

/// Akses data tabel `kategori_menu`.
class KategoriMenuRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  /// Semua kategori menu, urut nama.
  Future<List<KategoriMenu>> semua() async {
    final db = await _db;
    final rows = await db.query('kategori_menu', orderBy: 'nama ASC');
    return rows.map(KategoriMenu.fromMap).toList();
  }

  Future<int> tambah(KategoriMenu kategori) async {
    final db = await _db;
    return db.insert('kategori_menu', kategori.toMap());
  }

  Future<void> ubah(KategoriMenu kategori) async {
    final db = await _db;
    await db.update(
      'kategori_menu',
      kategori.toMap(),
      where: 'id = ?',
      whereArgs: [kategori.id],
    );
  }

  /// Hapus kategori. Panggil [jumlahMenuDipakai] dulu sebelum menghapus.
  Future<void> hapus(int id) async {
    final db = await _db;
    await db.delete('kategori_menu', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah menu yang masih memakai kategori ini.
  Future<int> jumlahMenuDipakai(int kategoriId) async {
    final db = await _db;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM menu WHERE kategori_id = ?',
      [kategoriId],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }

  /// Apakah sudah ada kategori dengan nama yang sama.
  Future<bool> namaSudahAda(String nama, {int? kecualiId}) async {
    final db = await _db;
    final hasil = await db.query(
      'kategori_menu',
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
