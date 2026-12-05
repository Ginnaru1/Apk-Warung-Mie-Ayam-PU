import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/profil_provider.dart';

/// Dialog ubah profil warung. Mengembalikan true bila tersimpan.
Future<bool> tampilkanDialogProfil(BuildContext context) async {
    final profil = context.read<ProfilProvider>();
    final namaController = TextEditingController(text: profil.nama);
    final alamatController = TextEditingController(text: profil.alamat);
    final footerController = TextEditingController(text: profil.footer);

    final simpan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        String? galat;
        return StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            title: const Text('Profil Warung'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: namaController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama warung'),
                  ),
                  const SizedBox(height: AppSizes.jarakKecil),
                  TextField(
                    controller: alamatController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Alamat'),
                  ),
                  const SizedBox(height: AppSizes.jarakKecil),
                  TextField(
                    controller: footerController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Teks footer nota',
                    ),
                  ),
                  if (galat != null) ...[
                    const SizedBox(height: AppSizes.jarakKecil),
                    Text(
                      galat!,
                      style: const TextStyle(
                        color: AppColors.pengeluaran,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final pesan = await profil.simpan(
                    nama: namaController.text,
                    alamat: alamatController.text,
                    footer: footerController.text,
                  );
                  if (pesan != null) {
                    setStateDialog(() => galat = pesan);
                    return;
                  }
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(true);
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
        );
      },
    );

    namaController.dispose();
    alamatController.dispose();
    footerController.dispose();
    return simpan == true;
  }
