import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/laporan.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../widgets/grafik_pemasukan_pengeluaran.dart';
import '../../widgets/kartu_ringkasan.dart';
import '../../widgets/kartu_ringkasan_bulan.dart';
import '../../widgets/keadaan_kosong.dart';
import '../menu/data_menu_screen.dart';
import '../pengaturan/pengaturan_screen.dart';
import '../pengeluaran/pengeluaran_screen.dart';

/// Tab Beranda: ringkasan hari ini, laba, ringkasan bulan, grafik 7 hari,
/// menu terlaris, dan tombol cepat.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DashboardProvider>().muat();
    });
  }

  Future<void> _buka(Widget layar) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => layar),
    );
    // Data berubah setelah kembali dari kasir / pengeluaran.
    if (mounted) context.read<DashboardProvider>().muat();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final sekarang = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.namaAplikasi),
            Text(
              formatTanggalPanjang(sekarang),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Data Menu',
            icon: const Icon(Icons.restaurant_menu),
            onPressed: () => _buka(const DataMenuScreen()),
          ),
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _buka(const PengaturanScreen()),
          ),
        ],
      ),
      body: provider.memuat && provider.hariIni == RingkasanLaporan.kosong
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: provider.muat,
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.jarakSedang),
                children: _isi(provider),
              ),
            ),
    );
  }

  List<Widget> _isi(DashboardProvider provider) {
    if (provider.galat != null) {
      return [
        KeadaanKosong(
          ikon: Icons.error_outline,
          pesan: provider.galat!,
          aksiLabel: 'Coba lagi',
          onAksi: provider.muat,
        ),
      ];
    }

    final hariIni = provider.hariIni;
    final bulanIni = provider.bulanIni;

    return [
      // Dua kartu sejajar: pemasukan & pengeluaran hari ini.
      Row(
        children: [
          Expanded(
            child: KartuRingkasan(
              label: 'Pemasukan',
              nilai: hariIni.pemasukan,
              warna: AppColors.pemasukan,
              ikon: Icons.south_west,
            ),
          ),
          const SizedBox(width: AppSizes.jarakKecil),
          Expanded(
            child: KartuRingkasan(
              label: 'Pengeluaran',
              nilai: hariIni.pengeluaran,
              warna: AppColors.pengeluaran,
              ikon: Icons.north_east,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSizes.jarakKecil),

      // Kartu lebar laba hari ini (Primary).
      KartuRingkasan(
        label: 'Laba hari ini',
        nilai: hariIni.laba,
        warna: AppColors.primary,
        ikon: Icons.savings_outlined,
        sorot: true,
      ),
      const SizedBox(height: AppSizes.jarakBesar),

      KartuRingkasanBulan(bulan: bulanIni),
      const SizedBox(height: AppSizes.jarakBesar),

      _judul('Grafik 7 hari terakhir'),
      const SizedBox(height: AppSizes.jarakKecil),
      GrafikPemasukanPengeluaran(data: provider.grafik, tinggi: 180),
      const SizedBox(height: AppSizes.jarakBesar),

      _judul('Menu terlaris hari ini'),
      const SizedBox(height: AppSizes.jarakKecil),
      _menuTerlaris(hariIni.menuTerlaris),
      const SizedBox(height: AppSizes.jarakBesar),

      // Tombol besar di bawah.
      ElevatedButton.icon(
        onPressed: () =>
            context.read<NavigationProvider>().pindahTab(
                  NavigationProvider.tabKasir,
                ),
        icon: const Icon(Icons.point_of_sale),
        label: const Text('Mulai Kasir'),
      ),
      const SizedBox(height: AppSizes.jarakKecil),
      OutlinedButton.icon(
        onPressed: () => _buka(const PengeluaranScreen()),
        icon: const Icon(Icons.payments_outlined),
        label: const Text('Catat Pengeluaran'),
      ),
      const SizedBox(height: AppSizes.jarakBesar),
    ];
  }

  Widget _judul(String teks) {
    return Text(
      teks,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _menuTerlaris(List<PenjualanMenu> daftar) {
    if (daftar.isEmpty) {
      return const Text(
        'Belum ada penjualan hari ini',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      );
    }

    // Ambil 3 teratas saja.
    final teratas = daftar.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Column(
        children: [
          for (var i = 0; i < teratas.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.jarakKecil),
                  Expanded(
                    child: Text(
                      teratas[i].namaMenu,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Text(
                    '${teratas[i].porsi} porsi',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
