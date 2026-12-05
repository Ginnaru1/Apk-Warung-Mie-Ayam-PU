import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../data/models/detail_transaksi.dart';
import '../data/models/transaksi.dart';

/// Banner merah penanda transaksi yang sudah dibatalkan.
class BannerBatal extends StatelessWidget {
  final Transaksi transaksi;

  const BannerBatal({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.jarakSedang),
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: AppColors.pengeluaran.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Row(
        children: [
          const Icon(Icons.cancel, color: AppColors.pengeluaran),
          const SizedBox(width: AppSizes.jarakKecil),
          Expanded(
            child: Text(
              'Transaksi dibatalkan'
              '${transaksi.alasanBatal == null ? '' : ': ${transaksi.alasanBatal}'}',
              style: const TextStyle(color: AppColors.pengeluaran),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan pembayaran satu transaksi.
class KartuInfoTransaksi extends StatelessWidget {
  final Transaksi transaksi;

  const KartuInfoTransaksi({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.jarakSedang),
        child: Column(
          children: [
            _Baris('Waktu', formatTanggalJam(transaksi.waktu)),
            _Baris(
              'Jenis',
              transaksi.jenisPesanan == 'bungkus'
                  ? 'Bungkus'
                  : 'Makan di tempat',
            ),
            _Baris('Metode', labelMetodeBayar(transaksi.metodeBayar)),
            const Divider(),
            _Baris('Subtotal', formatRupiah(transaksi.subtotal)),
            if (transaksi.diskon > 0)
              _Baris('Diskon', '- ${formatRupiah(transaksi.diskon)}'),
            _Baris('Total', formatRupiah(transaksi.total), tebal: true),
            _Baris('Bayar', formatRupiah(transaksi.bayar)),
            _Baris('Kembalian', formatRupiah(transaksi.kembalian)),
          ],
        ),
      ),
    );
  }
}

/// Daftar item sebuah transaksi.
class KartuItemTransaksi extends StatelessWidget {
  final Transaksi transaksi;
  final List<DetailTransaksi> detail;

  const KartuItemTransaksi({
    super.key,
    required this.transaksi,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.jarakSedang),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Item Pesanan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSizes.jarakKecil),
            for (final item in detail) _BarisItem(item, dibatalkan: transaksi.dibatalkan),
          ],
        ),
      ),
    );
  }
}

/// Label metode bayar yang ramah dibaca.
String labelMetodeBayar(String metode) {
  if (metode == 'tunai') return 'Tunai';
  if (metode == 'qris') return 'QRIS';
  return 'Transfer';
}

class _Baris extends StatelessWidget {
  final String label;
  final String nilai;
  final bool tebal;

  const _Baris(this.label, this.nilai, {this.tebal = false});

  @override
  Widget build(BuildContext context) {
    final gaya = TextStyle(
      fontSize: tebal ? 16 : 14,
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
      color: AppColors.textDark,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: gaya),
          const Spacer(),
          Text(nilai, style: gaya),
        ],
      ),
    );
  }
}

class _BarisItem extends StatelessWidget {
  final DetailTransaksi item;
  final bool dibatalkan;

  const _BarisItem(this.item, {required this.dibatalkan});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.namaMenu,
                  style: TextStyle(
                    color: AppColors.textDark,
                    decoration: dibatalkan
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              Text(formatRupiah(item.subtotal)),
            ],
          ),
          Text(
            '${item.jumlah} x ${formatRupiah(item.hargaSatuan)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (item.catatan != null)
            Text(
              item.catatan!,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.primaryDark,
              ),
            ),
        ],
      ),
    );
  }
}
