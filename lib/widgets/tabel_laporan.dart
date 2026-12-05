import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Tabel sederhana di dalam kartu: judul, header kolom, dan baris data.
class TabelLaporan extends StatelessWidget {
  final String judul;
  final bool kosong;
  final String pesanKosong;
  final List<String> kolom;
  final List<List<String>> baris;

  const TabelLaporan({
    super.key,
    required this.judul,
    required this.kosong,
    required this.pesanKosong,
    required this.kolom,
    required this.baris,
  });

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
            judul,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          if (kosong)
            Text(
              pesanKosong,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            )
          else ...[
            Row(
              children: [
                for (var i = 0; i < kolom.length; i++)
                  Expanded(
                    flex: i == 0 ? 3 : 2,
                    child: Text(
                      kolom[i],
                      textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const Divider(height: AppSizes.jarakBesar),
            for (final barisData in baris)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    for (var i = 0; i < barisData.length; i++)
                      Expanded(
                        flex: i == 0 ? 3 : 2,
                        child: Text(
                          barisData[i],
                          textAlign:
                              i == 0 ? TextAlign.left : TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
