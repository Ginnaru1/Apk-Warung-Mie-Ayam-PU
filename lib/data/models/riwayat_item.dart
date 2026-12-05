import 'transaksi.dart';

/// Satu baris daftar riwayat: transaksi + jumlah porsi itemnya.
class RiwayatItem {
  final Transaksi transaksi;
  final int jumlahItem;

  const RiwayatItem({required this.transaksi, required this.jumlahItem});
}
