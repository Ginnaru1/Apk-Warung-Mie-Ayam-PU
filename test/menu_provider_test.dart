import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/menu.dart';

void main() {
  test('menu dari map dan balik lagi ke map', () {
    final menu = Menu.fromMap({
      'id': 3,
      'nama': 'Mie Ayam',
      'harga': 12000,
      'kategori_id': 1,
      'aktif': 1,
    });
    expect(menu.id, 3);
    expect(menu.nama, 'Mie Ayam');
    expect(menu.harga, 12000);
    expect(menu.aktif, isTrue);

    final map = menu.toMap();
    expect(map['aktif'], 1);
    expect(map['kategori_id'], 1);
  });

  test('menu nonaktif terbaca sebagai aktif == false', () {
    final menu = Menu.fromMap({
      'id': 4,
      'nama': 'Es Teh',
      'harga': 4000,
      'kategori_id': 3,
      'aktif': 0,
    });
    expect(menu.aktif, isFalse);
  });

  test('copyWith hanya mengubah field yang diberikan', () {
    const asli = Menu(id: 1, nama: 'Bakso', harga: 10000, kategoriId: 2);
    final baru = asli.copyWith(aktif: false);
    expect(baru.nama, 'Bakso');
    expect(baru.harga, 10000);
    expect(baru.kategoriId, 2);
    expect(baru.aktif, isFalse);
  });
}
