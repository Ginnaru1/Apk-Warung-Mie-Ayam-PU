import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/kasir_provider.dart';

/// Dialog untuk mengubah catatan satu item pesanan.
/// Mengembalikan teks catatan baru, atau null jika dibatalkan.
Future<String?> tampilkanDialogCatatan(
  BuildContext context, {
  required String namaMenu,
  required String? catatanAwal,
}) async {
  final controller = TextEditingController(text: catatanAwal ?? '');

  final hasil = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Catatan: $namaMenu'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Contoh: tanpa mie, pedas',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(dialogContext).pop(controller.text),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  controller.dispose();
  return hasil;
}

/// Dialog diskon: pilih nominal atau persen lalu isi angkanya.
/// Mengembalikan (nilai, jenis) atau null jika dibatalkan.
Future<(int, JenisDiskon)?> tampilkanDialogDiskon(
  BuildContext context, {
  required int nilaiAwal,
  required JenisDiskon jenisAwal,
}) async {
  final controller = TextEditingController(
    text: nilaiAwal > 0 ? formatAngka(nilaiAwal) : '',
  );
  var jenis = jenisAwal;

  final hasil = await showDialog<(int, JenisDiskon)>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Diskon'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<JenisDiskon>(
                  segments: const [
                    ButtonSegment(
                      value: JenisDiskon.nominal,
                      label: Text('Rp'),
                    ),
                    ButtonSegment(
                      value: JenisDiskon.persen,
                      label: Text('%'),
                    ),
                  ],
                  selected: {jenis},
                  onSelectionChanged: (pilihan) =>
                      setStateDialog(() => jenis = pilihan.first),
                ),
                const SizedBox(height: AppSizes.jarakSedang),
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: jenis == JenisDiskon.nominal
                        ? 'Nominal diskon'
                        : 'Persen diskon',
                    suffixText: jenis == JenisDiskon.persen ? '%' : null,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  final angka = int.tryParse(
                        controller.text.replaceAll(RegExp(r'[^0-9]'), ''),
                      ) ??
                      0;
                  Navigator.of(dialogContext).pop((angka, jenis));
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
  return hasil;
}
