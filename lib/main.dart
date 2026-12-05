import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/kasir_provider.dart';
import 'providers/laporan_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/pengeluaran_provider.dart';
import 'providers/profil_provider.dart';
import 'providers/riwayat_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Muat data bahasa Indonesia untuk format tanggal.
  await initializeDateFormatting('id_ID');

  // Siapkan PIN sebelum UI tampil supaya tidak berkedip.
  final auth = AuthProvider();
  await auth.muat();

  // Profil warung dipakai di nota dan laporan PDF.
  final profil = ProfilProvider();
  await profil.muat();

  runApp(
    MultiProvider(
      providers: [
        // Auth selalu tersedia; provider lain ditambahkan per modul.
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<MenuProvider>(create: (_) => MenuProvider()),
        ChangeNotifierProvider<KasirProvider>(create: (_) => KasirProvider()),
        ChangeNotifierProvider<RiwayatProvider>(create: (_) => RiwayatProvider()),
        ChangeNotifierProvider<PengeluaranProvider>(
          create: (_) => PengeluaranProvider(),
        ),
        ChangeNotifierProvider<LaporanProvider>(
          create: (_) => LaporanProvider(),
        ),
        ChangeNotifierProvider<DashboardProvider>(
          create: (_) => DashboardProvider(),
        ),
        ChangeNotifierProvider<ProfilProvider>.value(value: profil),
        ChangeNotifierProvider<NavigationProvider>(
          create: (_) => NavigationProvider(),
        ),
      ],
      child: const KasirApp(),
    ),
  );
}
