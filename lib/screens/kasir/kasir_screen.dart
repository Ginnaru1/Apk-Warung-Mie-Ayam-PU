import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/kasir_provider.dart';
import 'panel_menu.dart';
import 'panel_pesanan.dart';

/// Layar Kasir (POS).
/// Lebar >= 700 dp: dua panel (pesanan kiri 35%, menu kanan 65%).
/// Lebar < 700 dp: satu panel menu + bar bawah "Lihat Pesanan".
class KasirScreen extends StatelessWidget {
  const KasirScreen({super.key});

  void _bukaPesanan(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusKartu),
        ),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.85,
        child: const PanelPesanan(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan pesanan',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () {
              final kasir = context.read<KasirProvider>();
              if (!kasir.kosong) kasir.kosongkan();
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth;
          if (lebar >= AppSizes.batasTablet) {
            // Dua panel untuk tablet / landscape.
            return Row(
              children: [
                SizedBox(
                  width: lebar * 0.35,
                  child: const PanelPesanan(),
                ),
                const VerticalDivider(width: 1),
                const Expanded(child: PanelMenu()),
              ],
            );
          }
          // Satu panel untuk HP.
          return Column(
            children: [
              const Expanded(child: PanelMenu()),
              const _BarBawahPesanan(),
            ],
          );
        },
      ),
    );
  }
}

/// Bar bawah di HP: ringkasan singkat + tombol Lihat Pesanan.
class _BarBawahPesanan extends StatelessWidget {
  const _BarBawahPesanan();

  @override
  Widget build(BuildContext context) {
    final kasir = context.watch<KasirProvider>();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.jarakSedang,
          AppSizes.jarakKecil,
          AppSizes.jarakSedang,
          AppSizes.jarakKecil,
        ),
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusKartu),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${kasir.totalPorsi} item',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    formatRupiah(kasir.total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: kasir.kosong
                  ? null
                  : () => KasirScreen()._bukaPesanan(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(150, AppSizes.tinggiTombol),
              ),
              child: const Text('Lihat Pesanan'),
            ),
          ],
        ),
      ),
    );
  }
}
