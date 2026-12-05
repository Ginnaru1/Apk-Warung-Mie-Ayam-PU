import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Deretan empat titik indikator PIN.
class PinDots extends StatelessWidget {
  final int jumlahTerisi;
  final int jumlahTotal;
  final bool galat;

  const PinDots({
    super.key,
    required this.jumlahTerisi,
    this.jumlahTotal = 4,
    this.galat = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaAktif = galat ? AppColors.pengeluaran : AppColors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(jumlahTotal, (index) {
        final terisi = index < jumlahTerisi;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: terisi ? warnaAktif : Colors.transparent,
            border: Border.all(
              color: terisi ? warnaAktif : AppColors.textSecondary,
              width: 2,
            ),
          ),
        );
      }),
    );
  }
}

/// Numpad 3x4 untuk memasukkan PIN.
class PinPad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onHapus;
  final bool aktif;

  const PinPad({
    super.key,
    required this.onDigit,
    required this.onHapus,
    this.aktif = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final baris in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          _barisAngka(baris),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 88, height: 64),
            _tombolAngka('0'),
            _tombolHapus(),
          ],
        ),
      ],
    );
  }

  Widget _barisAngka(List<String> angka) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: angka.map(_tombolAngka).toList(),
    );
  }

  Widget _tombolAngka(String angka) {
    return SizedBox(
      width: 88,
      height: 64,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: TextButton(
          onPressed: aktif ? () => onDigit(angka) : null,
          style: TextButton.styleFrom(
            shape: const CircleBorder(),
            foregroundColor: AppColors.textDark,
            textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          ),
          child: Text(angka),
        ),
      ),
    );
  }

  Widget _tombolHapus() {
    return SizedBox(
      width: 88,
      height: 64,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: IconButton(
          onPressed: aktif ? onHapus : null,
          icon: const Icon(Icons.backspace_outlined),
          tooltip: 'Hapus',
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Kerangka layar PIN: logo, judul, titik, pesan galat, dan numpad.
class PinEntryScaffold extends StatelessWidget {
  final String judul;
  final String? pesanGalat;
  final int jumlahTerisi;
  final ValueChanged<String> onDigit;
  final VoidCallback onHapus;
  final Widget? aksiBawah;

  const PinEntryScaffold({
    super.key,
    required this.judul,
    required this.jumlahTerisi,
    required this.onDigit,
    required this.onHapus,
    this.pesanGalat,
    this.aksiBawah,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.jarakBesar),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.storefront, size: 56, color: AppColors.primary),
                const SizedBox(height: AppSizes.jarakSedang),
                Text(
                  AppStrings.namaAplikasi,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppSizes.jarakBesar * 2),
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppSizes.jarakBesar),
                PinDots(jumlahTerisi: jumlahTerisi, galat: pesanGalat != null),
                const SizedBox(height: AppSizes.jarakSedang),
                SizedBox(
                  height: 20,
                  child: Text(
                    pesanGalat ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.pengeluaran,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.jarakSedang),
                PinPad(onDigit: onDigit, onHapus: onHapus),
                if (aksiBawah != null) ...[
                  const SizedBox(height: AppSizes.jarakBesar),
                  aksiBawah!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
