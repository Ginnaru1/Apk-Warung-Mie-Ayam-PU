import 'package:material_ui/material_ui.dart';

/// Indeks tab bottom navigation yang sedang aktif.
///
/// Dipakai agar layar mana pun bisa berpindah tab (misalnya tombol
/// "Mulai Kasir" di Beranda atau "Pesanan Baru" di Nota) tanpa
/// menumpuk layar baru di atas HomeScreen.
class NavigationProvider extends ChangeNotifier {
  static const int tabBeranda = 0;
  static const int tabKasir = 1;
  static const int tabRiwayat = 2;
  static const int tabLaporan = 3;

  int _tab = tabBeranda;

  int get tab => _tab;

  void pindahTab(int index) {
    if (index == _tab) return;
    _tab = index;
    notifyListeners();
  }
}
