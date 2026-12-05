import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/menu.dart';

/// Akses data tabel `menu`.
class MenuRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  /// Semua menu (aktif maupun nonaktif), urut kategori lalu nama.
  Future<List<Menu>> semua() async {
    final db = await _db;
    final rows = await db.query(
      'menu',
      orderBy: 'kategori_id ASC, nama ASC',
    );
    return rows.map(Menu.fromMap).toList();
  }

  /// Hanya menu yang aktif, dipakai layar kasir.
  Future<List<Menu>> aktif() async {
    final db = await _db;
    final rows = await db.query(
      'menu',
      where: 'aktif = 1',
      orderBy: 'kategori_id ASC, nama ASC',
    );
    return rows.map(Menu.fromMap).toList();
  }

  Future<int> tambah(Menu menu) async {
    final db = await _db;
    return db.insert('menu', menu.toMap());
  }

  Future<void> ubah(Menu menu) async {
    final db = await _db;
    await db.update(
      'menu',
      menu.toMap(),
      where: 'id = ?',
      whereArgs: [menu.id],
    );
  }

  /// Nyalakan atau matikan menu tanpa menghapus datanya.
  Future<void> setAktif(int id, bool aktif) async {
    final db = await _db;
    await db.update(
      'menu',
      {'aktif': aktif ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Hapus menu. Hanya boleh jika menu belum pernah dipakai transaksi.
  Future<void> hapus(int id) async {
    final db = await _db;
    await db.delete('menu', where: 'id = ?', whereArgs: [id]);
  }

  /// Berapa kali menu ini muncul di riwayat transaksi.
  Future<int> jumlahDipakai(int menuId) async {
    final db = await _db;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM detail_transaksi WHERE menu_id = ?',
      [menuId],
    );
    return Sqflite.firstIntValue(hasil) ?? 0;
  }
}
