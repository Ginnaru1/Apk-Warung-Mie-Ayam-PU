import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/navigation_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../kasir/kasir_screen.dart';
import '../laporan/laporan_screen.dart';
import '../riwayat/riwayat_screen.dart';

/// Kerangka setelah login: bottom navigation 4 tab.
/// Beranda, Kasir, Riwayat, Laporan.
///
/// Tab aktif disimpan di [NavigationProvider] supaya layar lain bisa
/// berpindah tab tanpa membuat route baru di atas kerangka ini.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navigasi = context.watch<NavigationProvider>();

    return Scaffold(
      body: IndexedStack(
        index: navigasi.tab,
        children: const [
          DashboardScreen(),
          KasirScreen(),
          RiwayatScreen(),
          LaporanScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigasi.tab,
        onDestinationSelected: navigasi.pindahTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
