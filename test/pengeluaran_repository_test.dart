import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/database_helper.dart';
import 'package:kasir_mie_ayam/data/models/pengeluaran.dart';
import 'package:kasir_mie_ayam/data/repositories/pengeluaran_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Uji pengeluaran memakai SQLite sungguhan.
void main() {
  late Directory folder;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasir_pengeluaran');
    await databaseFactory.setDatabasesPath(folder.path);
    await DatabaseHelper.instance.tutup();
  });

  tearDown(() async {
    await DatabaseHelper.instance.tutup();
    await folder.delete(recursive: true);
  });

  test('tambah, ubah, dan hapus pengeluaran', () async {
    final repo = PengeluaranRepository();
    final kategori = await repo.semuaKategori();
    expect(kategori.length, 5); // seed: Bahan Baku, Gas, Listrik, Upah, Lain-lain

    final id = await repo.tambah(
      Pengeluaran(
        tanggal: DateTime(2026, 11, 30, 9),
        kategoriId: kategori.first.id,
        keterangan: 'Beli mie',
        jumlah: 50000,
      ),
    );

    final daftar = await repo.perTanggal(DateTime(2026, 11, 30));
    expect(daftar.length, 1);
    expect(daftar.first.jumlah, 50000);
    expect(daftar.first.keterangan, 'Beli mie');

    await repo.ubah(
      Pengeluaran(
        id: id,
        tanggal: DateTime(2026, 11, 30, 9),
        kategoriId: kategori.first.id,
        keterangan: 'Beli mie 5 kg',
        jumlah: 60000,
      ),
    );

    final setelahUbah = await repo.perTanggal(DateTime(2026, 11, 30));
    expect(setelahUbah.first.jumlah, 60000);
    expect(setelahUbah.first.keterangan, 'Beli mie 5 kg');

    await repo.hapus(id);
    expect((await repo.perTanggal(DateTime(2026, 11, 30))).length, 0);
  });

  test('total harian dan bulanan dihitung benar', () async {
    final repo = PengeluaranRepository();
    final kategori = await repo.semuaKategori();

    await repo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 8),
      kategoriId: kategori.first.id,
      jumlah: 25000,
    ));
    await repo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 15),
      kategoriId: kategori[1].id,
      jumlah: 15000,
    ));
    await repo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 2, 10),
      kategoriId: kategori[2].id,
      jumlah: 100000,
    ));

    expect(await repo.totalTanggal(DateTime(2026, 11, 30)), 40000);

    final bulan = await repo.perBulan(DateTime(2026, 11, 30));
    expect(bulan.length, 3);
    expect(
      bulan.fold<int>(0, (total, item) => total + item.jumlah),
      140000,
    );
  });

  test('pengeluaran bulan lain tidak ikut terhitung', () async {
    final repo = PengeluaranRepository();
    final kategori = await repo.semuaKategori();

    await repo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 12, 1, 9),
      kategoriId: kategori.first.id,
      jumlah: 70000,
    ));

    final november = await repo.perBulan(DateTime(2026, 11, 30));
    expect(november, isEmpty);

    final desember = await repo.perBulan(DateTime(2026, 12, 15));
    expect(desember.length, 1);
  });

  test('kategori yang masih dipakai tidak boleh dihapus', () async {
    final repo = PengeluaranRepository();
    final kategori = await repo.semuaKategori();
    final idKategori = kategori.first.id!;

    await repo.tambah(Pengeluaran(
      tanggal: DateTime(2026, 11, 30, 9),
      kategoriId: idKategori,
      jumlah: 10000,
    ));

    expect(await repo.jumlahDipakaiKategori(idKategori), 1);
  });

  test('nama kategori duplikat terdeteksi tanpa peduli huruf besar/kecil',
      () async {
    final repo = PengeluaranRepository();
    expect(await repo.namaKategoriSudahAda('gas'), isTrue);
    expect(await repo.namaKategoriSudahAda('GAS'), isTrue);
    expect(await repo.namaKategoriSudahAda('Sewa Tempat'), isFalse);
  });
}
