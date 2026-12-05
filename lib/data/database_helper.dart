import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Satu-satunya pintu akses SQLite.
/// UI dan Provider tidak boleh membuka database langsung;
/// akses lewat Repository -> DatabaseHelper.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _namaDatabase = 'kasir_mie_ayam.db';
  static const int _versiDatabase = 1;

  Database? _database;

  /// Ambil database, buat jika belum ada.
  Future<Database> get database async {
    final db = _database;
    if (db != null) return db;

    final folder = await getDatabasesPath();
    final path = join(folder, _namaDatabase);
    _database = await openDatabase(
      path,
      version: _versiDatabase,
      onCreate: _buatTabel,
    );
    return _database!;
  }

  /// Membuat seluruh tabel sesuai KONTEKS_PROYEK.md bagian 6.
  Future<void> _buatTabel(Database db, int versi) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE kategori_menu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE menu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        kategori_id INTEGER REFERENCES kategori_menu(id),
        aktif INTEGER NOT NULL DEFAULT 1
      )
    ''');

    batch.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor TEXT NOT NULL UNIQUE,
        waktu TEXT NOT NULL,
        jenis_pesanan TEXT NOT NULL,
        subtotal INTEGER NOT NULL,
        diskon INTEGER NOT NULL DEFAULT 0,
        total INTEGER NOT NULL,
        bayar INTEGER NOT NULL,
        kembalian INTEGER NOT NULL,
        metode_bayar TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'selesai',
        alasan_batal TEXT
      )
    ''');

    batch.execute('''
      CREATE TABLE detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL REFERENCES transaksi(id),
        menu_id INTEGER REFERENCES menu(id),
        nama_menu TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        catatan TEXT
      )
    ''');

    batch.execute('''
      CREATE TABLE kategori_pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        kategori_id INTEGER REFERENCES kategori_pengeluaran(id),
        keterangan TEXT,
        jumlah INTEGER NOT NULL
      )
    ''');

    await batch.commit(noResult: true);
    await _isiDataAwal(db);
  }

  /// Data awal (seed) sesuai KONTEKS_PROYEK.md bagian 6.
  Future<void> _isiDataAwal(Database db) async {
    final kategoriMenu = ['Mie', 'Tambahan', 'Minuman'];
    final idKategori = <String, int>{};

    for (final nama in kategoriMenu) {
      idKategori[nama] = await db.insert('kategori_menu', {'nama': nama});
    }

    final daftarMenu = <Map<String, Object?>>[
      {'nama': 'Mie Ayam', 'harga': 12000, 'kategori_id': idKategori['Mie']},
      {'nama': 'Mie Ayam Bakso', 'harga': 16000, 'kategori_id': idKategori['Mie']},
      {'nama': 'Mie Ayam Pangsit', 'harga': 15000, 'kategori_id': idKategori['Mie']},
      {'nama': 'Bakso', 'harga': 10000, 'kategori_id': idKategori['Tambahan']},
      {'nama': 'Pangsit Goreng', 'harga': 8000, 'kategori_id': idKategori['Tambahan']},
      {'nama': 'Es Teh', 'harga': 4000, 'kategori_id': idKategori['Minuman']},
      {'nama': 'Teh Hangat', 'harga': 3000, 'kategori_id': idKategori['Minuman']},
    ];

    for (final menu in daftarMenu) {
      await db.insert('menu', menu);
    }

    final kategoriPengeluaran = ['Bahan Baku', 'Gas', 'Listrik', 'Upah', 'Lain-lain'];
    for (final nama in kategoriPengeluaran) {
      await db.insert('kategori_pengeluaran', {'nama': nama});
    }
  }

  /// Hapus semua data lalu buat ulang (dipakai fitur pulihkan data).
  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('detail_transaksi');
    await db.delete('transaksi');
    await db.delete('pengeluaran');
    await db.delete('menu');
    await db.delete('kategori_menu');
    await db.delete('kategori_pengeluaran');
    await _isiDataAwal(db);
  }

  /// Tutup koneksi dan lupakan instance, agar pemanggilan berikutnya
  /// membuka database baru. Dipakai unit test.
  Future<void> tutup() async {
    await _database?.close();
    _database = null;
  }
}
