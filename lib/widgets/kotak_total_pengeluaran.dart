import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';

/// Kotak total pengeluaran (harian atau bulanan).
class KotakTotalPengeluaran extends StatelessWidget {
  final String label;
  final int nilai;

  const KotakTotalPengeluaran({
    super.key,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: AppColors.pengeluaran.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatRupiah(nilai),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.pengeluaran,
            ),
          ),
        ],
      ),
    );
  }
}
