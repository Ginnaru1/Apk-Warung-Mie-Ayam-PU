import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/laporan.dart';

/// Menghitung laporan laba rugi dari data transaksi dan pengeluaran.
///
/// Aturan penting: transaksi berstatus 'batal' TIDAK ikut dihitung.
class LaporanRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  /// Ringkasan lengkap untuk rentang tanggal [dari] s/d [sampai] (inklusif).
  Future<RingkasanLaporan> ringkasan(DateTime dari, DateTime sampai) async {
    final db = await _db;
    final awal = DateTime(dari.year, dari.month, dari.day);
    final akhir = DateTime(sampai.year, sampai.month, sampai.day)
        .add(const Duration(days: 1));

    final args = [awal.toIso8601String(), akhir.toIso8601String()];

    final hasil = await Future.wait([
      _pemasukan(db, args),
      _jumlahTransaksi(db, args),
      _jumlahPorsi(db, args),
      _pengeluaran(db, args),
      _menuTerlaris(db, args),
      _pengeluaranPerKategori(db, args),
    ]);

    return RingkasanLaporan(
      pemasukan: hasil[0] as int,
      jumlahTransaksi: hasil[1] as int,
      jumlahPorsi: hasil[2] as int,
      pengeluaran: hasil[3] as int,
      menuTerlaris: hasil[4] as List<PenjualanMenu>,
      pengeluaranPerKategori: hasil[5] as List<PengeluaranKategori>,
    );
  }

  /// Total pemasukan transaksi selesai (batal tidak dihitung).
  Future<int> _pemasukan(Database db, List<Object?> args) async {
    final rows = await db.rawQuery(
      "SELECT COALESCE(SUM(total), 0) AS nilai FROM transaksi "
      "WHERE status = 'selesai' AND waktu >= ? AND waktu < ?",
      args,
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Jumlah transaksi selesai.
  Future<int> _jumlahTransaksi(Database db, List<Object?> args) async {
    final rows = await db.rawQuery(
      "SELECT COUNT(*) AS jumlah FROM transaksi "
      "WHERE status = 'selesai' AND waktu >= ? AND waktu < ?",
      args,
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Jumlah porsi terjual (SUM detail_transaksi.jumlah) dari transaksi selesai.
  Future<int> _jumlahPorsi(Database db, List<Object?> args) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(d.jumlah), 0) AS porsi '
      'FROM detail_transaksi d '
      'JOIN transaksi t ON t.id = d.transaksi_id '
      "WHERE t.status = 'selesai' AND t.waktu >= ? AND t.waktu < ?",
      args,
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Total pengeluaran pada periode yang sama.
  Future<int> _pengeluaran(Database db, List<Object?> args) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(jumlah), 0) AS nilai FROM pengeluaran '
      'WHERE tanggal >= ? AND tanggal < ?',
      args,
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Menu terlaris berdasarkan jumlah porsi.
  Future<List<PenjualanMenu>> _menuTerlaris(
    Database db,
    List<Object?> args,
  ) async {
    final rows = await db.rawQuery(
      'SELECT d.nama_menu AS nama, SUM(d.jumlah) AS porsi, '
      '       SUM(d.subtotal) AS total '
      'FROM detail_transaksi d '
      'JOIN transaksi t ON t.id = d.transaksi_id '
      "WHERE t.status = 'selesai' AND t.waktu >= ? AND t.waktu < ? "
      'GROUP BY d.nama_menu '
      'ORDER BY porsi DESC, total DESC',
      args,
    );
    return [
      for (final row in rows)
        PenjualanMenu(
          namaMenu: row['nama'] as String,
          porsi: (row['porsi'] as int?) ?? 0,
          total: (row['total'] as int?) ?? 0,
        ),
    ];
  }

  /// Total pengeluaran per kategori.
  Future<List<PengeluaranKategori>> _pengeluaranPerKategori(
    Database db,
    List<Object?> args,
  ) async {
    final rows = await db.rawQuery(
      'SELECT COALESCE(k.nama, \'Lain-lain\') AS nama, '
      '       SUM(p.jumlah) AS total '
      'FROM pengeluaran p '
      'LEFT JOIN kategori_pengeluaran k ON k.id = p.kategori_id '
      'WHERE p.tanggal >= ? AND p.tanggal < ? '
      'GROUP BY p.kategori_id '
      'ORDER BY total DESC',
      args,
    );
    return [
      for (final row in rows)
        PengeluaranKategori(
          namaKategori: row['nama'] as String,
          total: (row['total'] as int?) ?? 0,
        ),
    ];
  }

  /// Pemasukan dan pengeluaran untuk N hari terakhir (termasuk hari ini),
  /// dipakai grafik batang di Dashboard.
  Future<List<TitikHarian>> harianTerakhir(int jumlahHari) async {
    final hariIni = DateTime.now();
    final awal = DateTime(hariIni.year, hariIni.month, hariIni.day)
        .subtract(Duration(days: jumlahHari - 1));
    return harianPadaRentang(awal, hariIni);
  }

  /// Pemasukan dan pengeluaran per hari pada rentang [dari] s/d [sampai].
  /// Hari tanpa transaksi tetap muncul dengan nilai 0.
  Future<List<TitikHarian>> harianPadaRentang(
    DateTime dari,
    DateTime sampai,
  ) async {
    final db = await _db;
    final awal = DateTime(dari.year, dari.month, dari.day);
    final akhirAwal = DateTime(sampai.year, sampai.month, sampai.day);
    final akhir = akhirAwal.add(const Duration(days: 1));

    final args = [awal.toIso8601String(), akhir.toIso8601String()];

    final masuk = await db.rawQuery(
      'SELECT waktu, total FROM transaksi '
      "WHERE status = 'selesai' AND waktu >= ? AND waktu < ?",
      args,
    );
    final keluar = await db.rawQuery(
      'SELECT tanggal, jumlah FROM pengeluaran '
      'WHERE tanggal >= ? AND tanggal < ?',
      args,
    );

    // Kelompokkan per tanggal lokal.
    final petaMasuk = <String, int>{};
    final petaKeluar = <String, int>{};

    for (final row in masuk) {
      final waktu = DateTime.parse(row['waktu'] as String);
      final kunci = _kunciHari(waktu);
      petaMasuk[kunci] = (petaMasuk[kunci] ?? 0) + (row['total'] as int);
    }
    for (final row in keluar) {
      final tanggal = DateTime.parse(row['tanggal'] as String);
      final kunci = _kunciHari(tanggal);
      petaKeluar[kunci] = (petaKeluar[kunci] ?? 0) + (row['jumlah'] as int);
    }

    final jumlahHari = akhirAwal.difference(awal).inDays + 1;
    return [
      for (var i = 0; i < jumlahHari; i++)
        () {
          final tanggal = awal.add(Duration(days: i));
          final kunci = _kunciHari(tanggal);
          return (
            tanggal: tanggal,
            pemasukan: petaMasuk[kunci] ?? 0,
            pengeluaran: petaKeluar[kunci] ?? 0,
          );
        }(),
    ];
  }

  String _kunciHari(DateTime tanggal) {
    final y = tanggal.year.toString().padLeft(4, '0');
    final m = tanggal.month.toString().padLeft(2, '0');
    final d = tanggal.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
