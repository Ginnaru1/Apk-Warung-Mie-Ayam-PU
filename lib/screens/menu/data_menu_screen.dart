import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/menu.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/keadaan_kosong.dart';
import 'form_menu_screen.dart';
import 'kelola_kategori_screen.dart';

/// Layar Data Menu: daftar menu per kategori, saklar aktif, tambah/ubah/hapus.
class DataMenuScreen extends StatefulWidget {
  const DataMenuScreen({super.key});

  @override
  State<DataMenuScreen> createState() => _DataMenuScreenState();
}

class _DataMenuScreenState extends State<DataMenuScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data setelah frame pertama supaya aman memanggil notifyListeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().muat();
    });
  }

  Future<void> _bukaForm({Menu? menu}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FormMenuScreen(menu: menu)),
    );
  }

  Future<void> _konfirmasiHapus(Menu menu) async {
    final provider = context.read<MenuProvider>();
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Menu?'),
        content: Text('Menu "${menu.nama}" akan dihapus permanen.'),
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

    // Repository menolak hapus jika menu sudah dipakai transaksi.
    final pesan = await provider.hapusMenu(menu);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan ?? 'Menu dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Menu'),
        actions: [
          IconButton(
            tooltip: 'Kelola Kategori',
            icon: const Icon(Icons.category_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const KelolaKategoriScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: _isi(provider),
    );
  }

  Widget _isi(MenuProvider provider) {
    if (provider.memuat && provider.daftarMenu.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.galat != null) {
      return KeadaanKosong(
        ikon: Icons.error_outline,
        pesan: provider.galat!,
        aksiLabel: 'Coba lagi',
        onAksi: provider.muat,
      );
    }
    if (provider.daftarMenu.isEmpty) {
      return KeadaanKosong(
        ikon: Icons.restaurant_menu,
        pesan: 'Belum ada menu.\nTekan Tambah Menu untuk mulai.',
        aksiLabel: 'Tambah Menu',
        onAksi: () => _bukaForm(),
      );
    }

    final perKategori = provider.menuPerKategori;

    // Urutkan kategori sesuai urutan daftar kategori, menu tanpa kategori di akhir.
    final urutan = <int?>[
      for (final kategori in provider.daftarKategori) kategori.id,
      if (perKategori.containsKey(null)) null,
    ];

    return RefreshIndicator(
      onRefresh: provider.muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.jarakBesar,
          AppSizes.jarakBesar,
          AppSizes.jarakBesar,
          96,
        ),
        children: [
          for (final kategoriId in urutan) ...[
            _judulKategori(provider.namaKategori(kategoriId)),
            for (final menu in perKategori[kategoriId] ?? const <Menu>[])
              _kartuMenu(menu),
            const SizedBox(height: AppSizes.jarakSedang),
          ],
        ],
      ),
    );
  }

  Widget _judulKategori(String nama) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.jarakKecil),
      child: Text(
        nama,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _kartuMenu(Menu menu) {
    final provider = context.read<MenuProvider>();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.jarakKecil),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
          onTap: () => _bukaForm(menu: menu),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.jarakSedang,
              AppSizes.jarakKecil,
              AppSizes.jarakKecil,
              AppSizes.jarakKecil,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.nama,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: menu.aktif
                              ? AppColors.textDark
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(menu.harga),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Saklar aktif/nonaktif langsung di kartu.
                Switch(
                  value: menu.aktif,
                  onChanged: (nilai) => provider.setMenuAktif(menu, nilai),
                ),
                IconButton(
                  tooltip: 'Hapus menu',
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.pengeluaran,
                  onPressed: () => _konfirmasiHapus(menu),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
