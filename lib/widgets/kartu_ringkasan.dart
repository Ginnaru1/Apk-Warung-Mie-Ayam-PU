import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';

/// Kartu ringkasan angka besar (pemasukan, pengeluaran, laba).
class KartuRingkasan extends StatelessWidget {
  final String label;
  final int nilai;
  final Color warna;
  final IconData ikon;
  final bool sorot;

  const KartuRingkasan({
    super.key,
    required this.label,
    required this.nilai,
    required this.warna,
    required this.ikon,
    this.sorot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: sorot ? warna : warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ikon,
                size: 16,
                color: sorot ? Colors.white : warna,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: sorot
                        ? Colors.white.withValues(alpha: 0.9)
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(nilai),
              style: TextStyle(
                fontSize: sorot ? 22 : 18,
                fontWeight: FontWeight.bold,
                color: sorot ? Colors.white : warna,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
