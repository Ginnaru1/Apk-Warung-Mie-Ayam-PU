import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/riwayat_item.dart';

/// Kartu satu transaksi di daftar riwayat.
class KartuRiwayat extends StatelessWidget {
  final RiwayatItem item;
  final VoidCallback onTap;

  const KartuRiwayat({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final transaksi = item.transaksi;
    final batal = transaksi.dibatalkan;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.jarakKecil),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.jarakSedang),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaksi.nomor,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    if (batal) _labelBatal(),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      formatJam(transaksi.waktu),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSizes.jarakKecil),
                    Text(
                      '${item.jumlahItem} item',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatRupiah(transaksi.total),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: batal
                            ? AppColors.textSecondary
                            : AppColors.textDark,
                        decoration: batal
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.jarakKecil),
                Row(
                  children: [
                    _chipMetode(transaksi.metodeBayar),
                    const SizedBox(width: AppSizes.jarakKecil),
                    _chipJenis(transaksi.jenisPesanan),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _labelBatal() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.pengeluaran,
        borderRadius: BorderRadius.circular(AppSizes.radiusChip),
      ),
      child: const Text(
        'Batal',
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _chipMetode(String metode) {
    final label = metode == 'tunai'
        ? 'Tunai'
        : metode == 'qris'
            ? 'QRIS'
            : 'Transfer';
    return _chip(label, AppColors.primary);
  }

  Widget _chipJenis(String jenis) {
    return _chip(
      jenis == 'bungkus' ? 'Bungkus' : 'Makan di tempat',
      AppColors.textSecondary,
    );
  }

  Widget _chip(String label, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusChip),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: warna),
      ),
    );
  }
}
