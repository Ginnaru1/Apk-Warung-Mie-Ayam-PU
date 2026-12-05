import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';

/// Hasil backup: path file JSON yang dibuat.
class HasilBackup {
  final String path;
  final int jumlahTabel;

  const HasilBackup({required this.path, required this.jumlahTabel});
}

/// Cadangkan dan pulihkan seluruh isi database ke satu file JSON.
///
/// Format: { "versi": 1, "dibuat": ISO, "tabel": { nama: [baris, ...] } }
class BackupRepository {
  /// Tabel yang dicadangkan, urut sesuai ketergantungan relasi.
  static const List<String> tabelUrut = [
    'kategori_menu',
    'menu',
    'kategori_pengeluaran',
    'pengeluaran',
    'transaksi',
    'detail_transaksi',
  ];

  /// Buat file backup di folder aplikasi dan kembalikan path-nya.
  Future<HasilBackup> buatBackup(String folderTujuan) async {
    final db = await DatabaseHelper.instance.database;
    final isi = <String, List<Map<String, Object?>>>{};

    for (final tabel in tabelUrut) {
      isi[tabel] = await db.query(tabel);
    }

    final data = {
      'versi': 1,
      'dibuat': DateTime.now().toIso8601String(),
      'tabel': isi,
    };

    final namaFile =
        'backup_kasir_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File(p.join(folderTujuan, namaFile));
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

    return HasilBackup(path: file.path, jumlahTabel: isi.length);
  }

  /// Bagikan file backup (misalnya ke WhatsApp / Drive).
  Future<void> bagikan(String path) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: 'application/json')],
        subject: 'Backup data Kasir Mie Ayam',
      ),
    );
  }

  /// Pulihkan database dari file JSON.
  /// Mengembalikan jumlah baris yang dipulihkan, atau melempar galat jika
  /// format file tidak dikenali.
  Future<int> pulihkanDariFile(String path) async {
    final teks = await File(path).readAsString();
    final data = jsonDecode(teks);
    return pulihkanDariJson(data);
  }

  /// Pulihkan dari objek JSON yang sudah di-decode (memudahkan unit test).
  Future<int> pulihkanDariJson(Object? data) async {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('File backup tidak dikenali.');
    }
    final tabel = data['tabel'];
    if (tabel is! Map<String, dynamic>) {
      throw const FormatException('File backup tidak berisi data tabel.');
    }

    final db = await DatabaseHelper.instance.database;
    var total = 0;

    // Kosongkan dulu lalu isi ulang, dalam satu transaksi database.
    await db.transaction((txn) async {
      // Urutan hapus dibalik agar relasi tidak dilanggar.
      for (final nama in tabelUrut.reversed) {
        await txn.delete(nama);
      }

      for (final nama in tabelUrut) {
        final baris = tabel[nama];
        if (baris is! List) continue;
        for (final item in baris) {
          if (item is! Map) continue;
          await txn.insert(
            nama,
            Map<String, Object?>.from(item),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          total++;
        }
      }
    });

    return total;
  }
}
