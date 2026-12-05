import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/providers/dashboard_provider.dart';
import 'package:kasir_mie_ayam/providers/kasir_provider.dart';
import 'package:kasir_mie_ayam/providers/laporan_provider.dart';
import 'package:kasir_mie_ayam/providers/menu_provider.dart';
import 'package:kasir_mie_ayam/providers/pengeluaran_provider.dart';
import 'package:kasir_mie_ayam/providers/riwayat_provider.dart';
import 'package:kasir_mie_ayam/providers/navigation_provider.dart';
import 'package:kasir_mie_ayam/providers/profil_provider.dart';
import 'package:kasir_mie_ayam/screens/home/home_screen.dart';
import 'package:kasir_mie_ayam/screens/kasir/nota_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uji ALUR NYATA dengan HomeScreen dan NotaScreen asli.
///
/// Catatan: widget test berjalan di zona FakeAsync, sedangkan sqflite
/// mengirim hasil query lewat port yang di-poll timer asli. Karena itu
/// di sini tidak ada akses database sama sekali (data dibuat sebagai objek).
void main() {
  late Transaksi transaksi;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    SharedPreferences.setMockInitialValues({});

    transaksi = Transaksi(
      id: 1,
      nomor: 'TRX-20261130-001',
      waktu: DateTime(2026, 11, 30, 12),
      jenisPesanan: 'bungkus',
      subtotal: 12000,
      total: 12000,
      bayar: 20000,
      kembalian: 8000,
      metodeBayar: 'tunai',
    );
  });

  Widget bungkusApp({
    required NavigationProvider navigasi,
    required ProfilProvider profil,
    required KasirProvider kasir,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<NavigationProvider>.value(value: navigasi),
        ChangeNotifierProvider<ProfilProvider>.value(value: profil),
        ChangeNotifierProvider<KasirProvider>.value(value: kasir),
        // Tab lain dirender oleh IndexedStack, jadi provider-nya wajib ada.
        // Provider ini tidak memuat data sendiri sampai layarnya meminta,
        // dan di test ini akses database tidak dijalankan.
        ChangeNotifierProvider<MenuProvider>(create: (_) => MenuProvider()),
        ChangeNotifierProvider<RiwayatProvider>(create: (_) => RiwayatProvider()),
        ChangeNotifierProvider<PengeluaranProvider>(
          create: (_) => PengeluaranProvider(),
        ),
        ChangeNotifierProvider<LaporanProvider>(create: (_) => LaporanProvider()),
        ChangeNotifierProvider<DashboardProvider>(
          create: (_) => DashboardProvider(),
        ),
      ],
      child: const MaterialApp(home: HomeScreen()),
    );
  }

  testWidgets('NotaScreen asli: Pesanan Baru kembali dengan bottom nav',
      (tester) async {
    final navigasi = NavigationProvider();
    final profil = ProfilProvider();
    final kasir = KasirProvider();

    await tester.pumpWidget(
      bungkusApp(navigasi: navigasi, profil: profil, kasir: kasir),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    navigasi.pindahTab(NavigationProvider.tabKasir);
    await tester.pump(const Duration(milliseconds: 50));

    final ctx = tester.element(find.byType(HomeScreen));
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (_) => NotaScreen(transaksi: transaksi)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Pesanan Baru'), findsOneWidget);

    await tester.tap(find.text('Pesanan Baru'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    // Nota benar-benar sudah dibuang dari tree, bukan sekadar tertutup.
    expect(find.byType(NotaScreen), findsNothing);
    expect(find.text('Pesanan Baru'), findsNothing);
    expect(navigasi.tab, NavigationProvider.tabKasir);
  });

  for (final ukuran in const [Size(320, 640), Size(360, 800), Size(412, 915)]) {
    testWidgets(
      'ukuran HP ${ukuran.width.toInt()}x${ukuran.height.toInt()}: '
      'Pesanan Baru kembali dengan bottom nav',
      (tester) async {
        tester.view.physicalSize = ukuran;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final navigasi = NavigationProvider();
        final profil = ProfilProvider();
        final kasir = KasirProvider();

        await tester.pumpWidget(
          bungkusApp(navigasi: navigasi, profil: profil, kasir: kasir),
        );
        await tester.pumpAndSettle();

        navigasi.pindahTab(NavigationProvider.tabKasir);
        await tester.pumpAndSettle();

        final ctx = tester.element(find.byType(HomeScreen));
        Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => NotaScreen(transaksi: transaksi)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Pesanan Baru'));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NotaScreen), findsNothing);
        expect(navigasi.tab, NavigationProvider.tabKasir);
      },
    );
  }

  testWidgets('Nota dari Riwayat: Pesanan Baru tetap kembali ke kerangka',
      (tester) async {
    final navigasi = NavigationProvider();
    final profil = ProfilProvider();
    final kasir = KasirProvider();

    await tester.pumpWidget(
      bungkusApp(navigasi: navigasi, profil: profil, kasir: kasir),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // Mulai dari tab Riwayat, bukan Kasir.
    navigasi.pindahTab(NavigationProvider.tabRiwayat);
    await tester.pump(const Duration(milliseconds: 50));

    final ctx = tester.element(find.byType(HomeScreen));
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (_) => NotaScreen(transaksi: transaksi)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pesanan Baru'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NotaScreen), findsNothing);
    // Tombol Pesanan Baru memang memindahkan ke tab Kasir.
    expect(navigasi.tab, NavigationProvider.tabKasir);
  });

  testWidgets('setelah Pesanan Baru, tab Beranda tetap bisa dipilih',
      (tester) async {
    final navigasi = NavigationProvider();
    final profil = ProfilProvider();
    final kasir = KasirProvider();

    await tester.pumpWidget(
      bungkusApp(navigasi: navigasi, profil: profil, kasir: kasir),
    );
    await tester.pump(const Duration(milliseconds: 50));

    navigasi.pindahTab(NavigationProvider.tabKasir);
    await tester.pump(const Duration(milliseconds: 50));

    final ctx = tester.element(find.byType(HomeScreen));
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (_) => NotaScreen(transaksi: transaksi)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('Pesanan Baru'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beranda'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(navigasi.tab, NavigationProvider.tabBeranda);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
