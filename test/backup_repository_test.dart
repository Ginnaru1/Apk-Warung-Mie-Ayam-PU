import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';
import 'package:kasir_mie_ayam/data/models/pengeluaran.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/data/repositories/backup_repository.dart';
import 'package:kasir_mie_ayam/data/repositories/pengeluaran_repository.dart';
import 'package:kasir_mie_ayam/data/repositories/transaksi_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji cadangkan & pulihkan data pada SQLite sungguhan.
void main() {
  late Directory folder;
  late BackupRepository backup;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasir_backup');
    await databaseFactory.setDatabasesPath(folder.path);
    await DatabaseHelper.instance.tutup();
    backup = BackupRepository();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folder.delete(recursive: true);
  });

  Future<void> isiContohData() async {
    final transaksiRepo = TransaksiRepository();
    final pengeluaranRepo = PengeluaranRepository();

    await transaksiRepo.simpan(
      Transaksi(
        nomor: '',
        waktu: DateTime(2026, 11, 30, 12),
        jenisPesanan: 'bungkus',
        subtotal: 16000,
        total: 16000,
        bayar: 20000,
        kembalian: 4000,
        metodeBayar: 'tunai',
      ),
      [
        const DetailTransaksi(
          transaksiId: 0,
          menuId: 1,
          namaMenu: 'Mie Ayam',
          hargaSatuan: 12000,
          jumlah: 1,
          subtotal: 12000,
        ),
        const DetailTransaksi(
          transaksiId: 0,
          menuId: 6,
          namaMenu: 'Es Teh',
          hargaSatuan: 4000,
          jumlah: 1,
          subtotal: 4000,
        ),
      ],
    );

    final kategori = await pengeluaranRepo.semuaKategori();
    await pengeluaranRepo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 9),
      kategoriId: kategori.first.id,
      keterangan: 'Beli mie',
      jumlah: 50000,
    ));
  }

  test('backup menghasilkan file JSON berisi semua tabel', () async {
    await isiContohData();
    final hasil = await backup.buatBackup(folder.path);

    final file = File(hasil.path);
    expect(await file.exists(), isTrue);

    final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(data['versi'], 1);
    final tabel = data['tabel'] as Map<String, dynamic>;

    expect((tabel['transaksi'] as List).length, 1);
    expect((tabel['detail_transaksi'] as List).length, 2);
    expect((tabel['pengeluaran'] as List).length, 1);
    expect((tabel['menu'] as List).length, 7); // seed
    expect((tabel['kategori_menu'] as List).length, 3);
  });

  test('pulihkan mengembalikan data yang sudah dihapus', () async {
    await isiContohData();
    final hasil = await backup.buatBackup(folder.path);
    final isi = jsonDecode(await File(hasil.path).readAsString());

    final db = await DatabaseHelper.instance.database;
    // Hapus semua data transaksi untuk mensimulasikan data hilang.
    await db.delete('detail_transaksi');
    await db.delete('transaksi');
    expect((await db.query('transaksi')).length, 0);

    final jumlah = await backup.pulihkanDariJson(isi);
    expect(jumlah, greaterThan(0));

    expect((await db.query('transaksi')).length, 1);
    expect((await db.query('detail_transaksi')).length, 2);
    expect((await db.query('pengeluaran')).length, 1);

    // Nomor transaksi dan harga tersalin tetap utuh.
    final trx = (await db.query('transaksi')).first;
    expect(trx['nomor'], 'TRX-20261130-001');
    expect(trx['total'], 16000);
  });

  test('file backup tidak valid ditolak dengan pesan jelas', () async {
    expect(
      () => backup.pulihkanDariJson({'bukan': 'backup'}),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => backup.pulihkanDariJson('teks'),
      throwsA(isA<FormatException>()),
    );
  });

  test('pulihkan tidak menggandakan data bila dijalankan dua kali', () async {
    await isiContohData();
    final hasil = await backup.buatBackup(folder.path);
    final isi = jsonDecode(await File(hasil.path).readAsString());

    await backup.pulihkanDariJson(isi);
    await backup.pulihkanDariJson(isi);

    final db = await DatabaseHelper.instance.database;
    expect((await db.query('transaksi')).length, 1);
    expect((await db.query('detail_transaksi')).length, 2);
  });
}
