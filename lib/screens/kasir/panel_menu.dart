import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/menu.dart';
import '../../providers/kasir_provider.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/kartu_menu.dart';

/// Grid menu + pencarian + chip kategori. Dipakai panel kanan kasir
/// dan tampilan HP satu panel.
class PanelMenu extends StatefulWidget {
  const PanelMenu({super.key});

  @override
  State<PanelMenu> createState() => _PanelMenuState();
}

class _PanelMenuState extends State<PanelMenu> {
  final TextEditingController _cariController = TextEditingController();
  int? _kategoriTerpilih; // null = Semua
  String _kataKunci = '';

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Muat menu sekali saat layar dibuka (bukan di dalam build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<MenuProvider>();
      if (provider.daftarMenu.isEmpty) provider.muat();
    });
  }

  List<Menu> _saring(List<Menu> semua) {
    return semua.where((menu) {
      final cocokKategori =
          _kategoriTerpilih == null || menu.kategoriId == _kategoriTerpilih;
      final cocokKata = _kataKunci.isEmpty ||
          menu.nama.toLowerCase().contains(_kataKunci.toLowerCase());
      return cocokKategori && cocokKata;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();
    final kasir = context.watch<KasirProvider>();

    final kategori = menuProvider.daftarKategori;
    final daftar = _saring(menuProvider.menuAktif);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSizes.jarakSedang),
          child: TextField(
            controller: _cariController,
            onChanged: (teks) => setState(() => _kataKunci = teks),
            decoration: InputDecoration(
              hintText: 'Cari menu...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _kataKunci.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _cariController.clear();
                        setState(() => _kataKunci = '');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.jarakSedang,
            ),
            children: [
              _chip('Semua', null),
              for (final item in kategori) _chip(item.nama, item.id),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.jarakKecil),
        Expanded(
          child: daftar.isEmpty
              ? const Center(
                  child: Text(
                    'Menu tidak ditemukan',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // 2 kolom di HP, 3-4 kolom di layar lebar.
                    final kolom = constraints.maxWidth >= 900
                        ? 4
                        : constraints.maxWidth >= 600
                            ? 3
                            : 2;
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.jarakSedang,
                        AppSizes.jarakKecil,
                        AppSizes.jarakSedang,
                        AppSizes.jarakBesar,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: kolom,
                        crossAxisSpacing: AppSizes.jarakKecil,
                        mainAxisSpacing: AppSizes.jarakKecil,
                        childAspectRatio: 1.35,
                      ),
                      itemCount: daftar.length,
                      itemBuilder: (context, index) {
                        final menu = daftar[index];
                        return KartuMenu(
                          menu: menu,
                          jumlahDiKeranjang: kasir.jumlahDiKeranjang(menu.id),
                          onTap: () => kasir.tambahMenu(menu),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, int? kategoriId) {
    final terpilih = _kategoriTerpilih == kategoriId;
    return Padding(
      padding: const EdgeInsets.only(right: AppSizes.jarakKecil),
      child: ChoiceChip(
        label: Text(label),
        selected: terpilih,
        onSelected: (_) => setState(() => _kategoriTerpilih = kategoriId),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: terpilih ? Colors.white : AppColors.textDark,
          fontSize: 13,
        ),
        backgroundColor: AppColors.cardBackground,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusChip),
        ),
      ),
    );
  }
}
