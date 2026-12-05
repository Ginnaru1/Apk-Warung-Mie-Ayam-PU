import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';

void main() {
  test('detail transaksi menyimpan salinan nama dan harga saat transaksi', () {
    const detail = DetailTransaksi(
      transaksiId: 10,
      menuId: 1,
      namaMenu: 'Mie Ayam',
      hargaSatuan: 12000,
      jumlah: 2,
      subtotal: 24000,
    );

    final map = detail.toMap();
    expect(map['nama_menu'], 'Mie Ayam');
    expect(map['harga_satuan'], 12000);
    expect(map['subtotal'], 24000);
  });

  test('copyWith mengisi transaksi_id hasil simpan tanpa kehilangan data', () {
    const detail = DetailTransaksi(
      transaksiId: 0,
      menuId: 6,
      namaMenu: 'Es Teh',
      hargaSatuan: 4000,
      jumlah: 3,
      subtotal: 12000,
      catatan: 'tanpa es',
    );

    final baru = detail.copyWith(transaksiId: 42);
    expect(baru.transaksiId, 42);
    expect(baru.namaMenu, 'Es Teh');
    expect(baru.jumlah, 3);
    expect(baru.catatan, 'tanpa es');
  });
}
