import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/kategori_menu.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/keadaan_kosong.dart';

/// Layar kelola kategori menu: tambah, ubah nama, hapus.
class KelolaKategoriScreen extends StatelessWidget {
  const KelolaKategoriScreen({super.key});

  Future<void> _tampilkanDialog(
    BuildContext context, {
    KategoriMenu? kategori,
  }) async {
    final controller = TextEditingController(text: kategori?.nama ?? '');
    final provider = context.read<MenuProvider>();

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        String? galat;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(kategori == null ? 'Tambah Kategori' : 'Ubah Kategori'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama kategori'),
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
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final nama = controller.text;
                    final pesan = kategori == null
                        ? await provider.tambahKategori(nama)
                        : await provider.ubahKategori(kategori, nama);
                    if (pesan != null) {
                      setStateDialog(() => galat = pesan);
                      return;
                    }
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop(nama);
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
    if (hasil != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.tersimpan)),
      );
    }
  }

  Future<void> _konfirmasiHapus(
    BuildContext context,
    KategoriMenu kategori,
  ) async {
    final provider = context.read<MenuProvider>();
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
    final provider = context.watch<MenuProvider>();
    final kategori = provider.daftarKategori;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: kategori.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.category_outlined,
              pesan: 'Belum ada kategori menu',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.jarakBesar,
                AppSizes.jarakBesar,
                AppSizes.jarakBesar,
                88,
              ),
              itemCount: kategori.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSizes.jarakKecil),
              itemBuilder: (context, index) {
                final item = kategori[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.category_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(item.nama),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Ubah nama',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _tampilkanDialog(context, kategori: item),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(Icons.delete_outline),
                          color: AppColors.pengeluaran,
                          onPressed: () => _konfirmasiHapus(context, item),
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
