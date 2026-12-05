import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/kategori_pengeluaran.dart';
import '../../providers/pengeluaran_provider.dart';

/// Layar kelola kategori pengeluaran.
class KategoriPengeluaranScreen extends StatelessWidget {
  const KategoriPengeluaranScreen({super.key});

  Future<void> _dialog(
    BuildContext context, {
    KategoriPengeluaran? kategori,
  }) async {
    final provider = context.read<PengeluaranProvider>();
    final controller = TextEditingController(text: kategori?.nama ?? '');

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        String? galat;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                kategori == null ? 'Tambah Kategori' : 'Ubah Kategori',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration:
                        const InputDecoration(labelText: 'Nama kategori'),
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
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final pesan = kategori == null
                        ? await provider.tambahKategori(controller.text)
                        : await provider.ubahKategori(
                            kategori,
                            controller.text,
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
            );
          },
        );
      },
    );

    controller.dispose();
    if (hasil == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.tersimpan)),
      );
    }
  }

  Future<void> _hapus(
    BuildContext context,
    KategoriPengeluaran kategori,
  ) async {
    final provider = context.read<PengeluaranProvider>();
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text('Kategori "${kategori.nama}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pengeluaran,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    final pesan = await provider.hapusKategori(kategori);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan ?? 'Kategori dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kategori = context.watch<PengeluaranProvider>().kategori;

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Pengeluaran')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _dialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.jarakBesar,
          AppSizes.jarakBesar,
          AppSizes.jarakBesar,
          88,
        ),
        itemCount: kategori.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSizes.jarakKecil),
        itemBuilder: (context, index) {
          final item = kategori[index];
          return Card(
            child: ListTile(
              leading: const Icon(
                Icons.label_outline,
                color: AppColors.primary,
              ),
              title: Text(item.nama),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ubah nama',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _dialog(context, kategori: item),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    color: AppColors.pengeluaran,
                    onPressed: () => _hapus(context, item),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
