import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Tampilan saat daftar kosong: ikon + kalimat ajakan.
class KeadaanKosong extends StatelessWidget {
  final IconData ikon;
  final String pesan;
  final String? aksiLabel;
  final VoidCallback? onAksi;

  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.pesan,
    this.aksiLabel,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    // Dipakai juga di panel Kasir dua panel yang tingginya bisa sangat pendek,
    // jadi isi harus bisa mengecil dan digulir alih-alih meluber (overflow).
    return LayoutBuilder(
      builder: (context, constraints) {
        final tinggiPendek = constraints.maxHeight < 180;
        // Saat tinggi tidak terbatas (mis. di dalam ListView), jangan pakai
        // minHeight: constraints.maxHeight karena nilainya Infinity.
        final tinggiTerbatas = constraints.maxHeight.isFinite;

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: tinggiTerbatas
                ? BoxConstraints(minHeight: constraints.maxHeight)
                : const BoxConstraints(),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.jarakBesar),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ikon,
                      size: tinggiPendek ? 28 : 56,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(
                      height: tinggiPendek
                          ? AppSizes.jarakKecil
                          : AppSizes.jarakSedang,
                    ),
                    Text(
                      pesan,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    if (aksiLabel != null && onAksi != null) ...[
                      const SizedBox(height: AppSizes.jarakBesar),
                      OutlinedButton(
                        onPressed: onAksi,
                        child: Text(aksiLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
