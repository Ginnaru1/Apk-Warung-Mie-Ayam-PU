import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../data/models/laporan.dart';

/// Kartu ringkasan pemasukan, pengeluaran, dan laba bulan berjalan.
class KartuRingkasanBulan extends StatelessWidget {
  final RingkasanLaporan bulan;

  const KartuRingkasanBulan({super.key, required this.bulan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ringkasan ${formatBulanTahun(DateTime.now())}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          _BarisBulan('Pemasukan', bulan.pemasukan, AppColors.pemasukan),
          _BarisBulan('Pengeluaran', bulan.pengeluaran, AppColors.pengeluaran),
          const Divider(height: AppSizes.jarakBesar),
          _BarisBulan(
            bulan.laba >= 0 ? 'Laba' : 'Rugi',
            bulan.laba.abs(),
            bulan.laba >= 0 ? AppColors.pemasukan : AppColors.pengeluaran,
            tebal: true,
          ),
        ],
      ),
    );
  }
}

class _BarisBulan extends StatelessWidget {
  final String label;
  final int nilai;
  final Color warna;
  final bool tebal;

  const _BarisBulan(
    this.label,
    this.nilai,
    this.warna, {
    this.tebal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: tebal ? 14 : 13,
              fontWeight: tebal ? FontWeight.w600 : FontWeight.normal,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            formatRupiah(nilai),
            style: TextStyle(
              fontSize: tebal ? 15 : 13,
              fontWeight: tebal ? FontWeight.bold : FontWeight.w600,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }
}
