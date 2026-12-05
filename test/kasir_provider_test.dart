import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/menu.dart';
import 'package:kasir_mie_ayam/providers/kasir_provider.dart';

const _mie = Menu(id: 1, nama: 'Mie Ayam', harga: 12000, kategoriId: 1);
const _esTeh = Menu(id: 6, nama: 'Es Teh', harga: 4000, kategoriId: 3);

void main() {
  late KasirProvider kasir;

  setUp(() => kasir = KasirProvider());

  test('keranjang kosong di awal', () {
    expect(kasir.kosong, isTrue);
    expect(kasir.subtotal, 0);
    expect(kasir.total, 0);
    expect(kasir.totalPorsi, 0);
  });

  test('menambah menu yang sama menambah jumlah, bukan baris baru', () {
    kasir.tambahMenu(_mie);
    kasir.tambahMenu(_mie);
    kasir.tambahMenu(_esTeh);

    expect(kasir.item.length, 2);
    expect(kasir.item.first.jumlah, 2);
    expect(kasir.totalPorsi, 3);
    expect(kasir.subtotal, 28000);
    expect(kasir.jumlahDiKeranjang(1), 2);
  });

  test('kurangi jumlah menghapus baris saat jumlah tinggal 1', () {
    kasir.tambahMenu(_mie);
    kasir.tambahMenu(_mie);
    kasir.kurangiJumlah(0);
    expect(kasir.item.first.jumlah, 1);
    kasir.kurangiJumlah(0);
    expect(kasir.kosong, isTrue);
  });

  test('diskon nominal dibatasi tidak melebihi subtotal', () {
    kasir.tambahMenu(_mie);
    kasir.setDiskon(20000, JenisDiskon.nominal);
    expect(kasir.nilaiDiskon, 12000);
    expect(kasir.total, 0);
  });

  test('diskon persen dihitung dari subtotal', () {
    kasir.tambahMenu(_mie);
    kasir.tambahMenu(_esTeh);
    kasir.setDiskon(10, JenisDiskon.persen);
    expect(kasir.nilaiDiskon, 1600);
    expect(kasir.total, 14400);
  });

  test('catatan kosong dianggap null', () {
    kasir.tambahMenu(_mie);
    kasir.setCatatan(0, '   ');
    expect(kasir.item.first.catatan, isNull);
    kasir.setCatatan(0, 'tanpa mie');
    expect(kasir.item.first.catatan, 'tanpa mie');
  });

  test('kosongkan mereset item dan diskon', () {
    kasir.tambahMenu(_mie);
    kasir.setDiskon(1000, JenisDiskon.nominal);
    kasir.kosongkan();
    expect(kasir.kosong, isTrue);
    expect(kasir.nilaiDiskon, 0);
  });
}
