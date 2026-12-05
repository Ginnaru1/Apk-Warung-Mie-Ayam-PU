import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/providers/navigation_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Meniru struktur nyata: kerangka utama (dengan NavigationBar) sebagai
/// route pertama, lalu layar Nota di-push di atasnya.
///
/// Yang diuji adalah perilaku tombol "Pesanan Baru": ia harus kembali ke
/// kerangka utama dan mengaktifkan tab Kasir, TANPA membuang kerangka itu.
/// Kerangka di sini memakai widget ringan pengganti HomeScreen agar test
/// tidak ikut memuat dashboard yang mengakses database.
void main() {
  testWidgets('Pesanan Baru kembali ke kerangka utama dan bottom nav tetap ada',
      (tester) async {
    final navigasi = NavigationProvider();
    final scaffoldKey = GlobalKey<ScaffoldMessengerState>();

    await tester.pumpWidget(
      ChangeNotifierProvider<NavigationProvider>.value(
        value: navigasi,
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldKey,
          home: const _KerangkaUtama(),
        ),
      ),
    );

    // Pindah ke tab Kasir dulu, lalu buka layar Nota di atas kerangka.
    await tester.tap(find.text('Kasir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('buka nota'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Baru'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Tekan Pesanan Baru.
    await tester.tap(find.text('Pesanan Baru'));
    await tester.pumpAndSettle();

    // Kerangka utama kembali, bottom navigation ada, tab Kasir aktif.
    expect(find.byType(_KerangkaUtama), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Pesanan Baru'), findsNothing);
    expect(navigasi.tab, NavigationProvider.tabKasir);
  });

  testWidgets('setelah Pesanan Baru, tab lain masih bisa dipilih',
      (tester) async {
    final navigasi = NavigationProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<NavigationProvider>.value(
        value: navigasi,
        child: const MaterialApp(home: _KerangkaUtama()),
      ),
    );

    await tester.tap(find.text('Kasir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('buka nota'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesanan Baru'));
    await tester.pumpAndSettle();

    // Pindah ke Beranda lewat bottom navigation.
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();

    expect(navigasi.tab, NavigationProvider.tabBeranda);
    expect(find.text('isi beranda'), findsOneWidget);
  });
}

/// Pengganti ringan HomeScreen: NavigationBar + isi per tab.
class _KerangkaUtama extends StatelessWidget {
  const _KerangkaUtama();

  @override
  Widget build(BuildContext context) {
    final navigasi = context.watch<NavigationProvider>();

    return Scaffold(
      body: IndexedStack(
        index: navigasi.tab,
        children: [
          const Center(child: Text('isi beranda')),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('isi kasir'),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const _LayarNota()),
                  ),
                  child: const Text('buka nota'),
                ),
              ],
            ),
          ),
          const Center(child: Text('isi riwayat')),
          const Center(child: Text('isi laporan')),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigasi.tab,
        onDestinationSelected: navigasi.pindahTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}

/// Meniru NotaScreen: memakai logika tombol Pesanan Baru yang sama.
class _LayarNota extends StatelessWidget {
  const _LayarNota();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nota')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            final navigasi = context.read<NavigationProvider>();
            Navigator.of(context).popUntil((route) => route.isFirst);
            navigasi.pindahTab(NavigationProvider.tabKasir);
          },
          child: const Text('Pesanan Baru'),
        ),
      ),
    );
  }
}
