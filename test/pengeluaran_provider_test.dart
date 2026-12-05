import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/pengeluaran.dart';

void main() {
  test('pengeluaran dari map dan balik ke map', () {
    final data = Pengeluaran.fromMap({
      'id': 7,
      'tanggal': DateTime(2026, 11, 30, 9).toIso8601String(),
      'kategori_id': 2,
      'keterangan': 'Beli gas',
      'jumlah': 25000,
    });

    expect(data.id, 7);
    expect(data.kategoriId, 2);
    expect(data.keterangan, 'Beli gas');
    expect(data.jumlah, 25000);
    expect(data.tanggal.day, 30);

    final map = data.toMap();
    expect(map['jumlah'], 25000);
    expect(map['kategori_id'], 2);
  });

  test('keterangan null tetap null saat disimpan', () {
    final data = Pengeluaran(
      tanggal: DateTime(2026, 11, 30),
      kategoriId: 1,
      jumlah: 10000,
    );
    expect(data.toMap()['keterangan'], isNull);
  });
}
