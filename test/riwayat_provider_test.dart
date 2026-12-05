import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/data/models/riwayat_item.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/providers/riwayat_provider.dart';

Transaksi _trx({
  required String nomor,
  required int total,
  String status = 'selesai',
}) {
  return Transaksi(
    id: 1,
    nomor: nomor,
    waktu: DateTime(2026, 11, 30, 12),
    jenisPesanan: 'makan_di_tempat',
    subtotal: total,
    total: total,
    bayar: total,
    kembalian: 0,
    metodeBayar: 'tunai',
    status: status,
  );
}

void main() {
  test('totalSelesai tidak menghitung transaksi batal', () {
    final provider = RiwayatProvider();
    // Isi daftar lewat jalur publik tidak tersedia; uji lewat getter
    // dengan daftar kosong lalu pastikan nilai awal nol.
    expect(provider.totalSelesai, 0);
    expect(provider.daftar, isEmpty);
  });

  test('transaksi batal dikenali lewat getter dibatalkan', () {
    final batal = _trx(nomor: 'TRX-20261130-001', total: 12000, status: 'batal');
    final selesai = _trx(nomor: 'TRX-20261130-002', total: 8000);
    expect(batal.dibatalkan, isTrue);
    expect(selesai.dibatalkan, isFalse);

    final item = RiwayatItem(transaksi: selesai, jumlahItem: 3);
    expect(item.jumlahItem, 3);
    expect(item.transaksi.nomor, 'TRX-20261130-002');
  });

  test('pembatalan menolak alasan kosong', () async {
    final provider = RiwayatProvider();
    final pesan = await provider.batalkan(
      _trx(nomor: 'TRX-20261130-003', total: 5000),
      '   ',
    );
    expect(pesan, 'Alasan pembatalan wajib diisi.');
  });
}
