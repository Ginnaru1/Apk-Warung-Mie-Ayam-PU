import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_mie_ayam/providers/navigation_provider.dart';

void main() {
  test('tab awal adalah Beranda', () {
    final nav = NavigationProvider();
    expect(nav.tab, NavigationProvider.tabBeranda);
    expect(nav.tab, 0);
  });

  test('pindahTab mengubah tab dan memberi notifikasi', () {
    final nav = NavigationProvider();
    var notifikasi = 0;
    nav.addListener(() => notifikasi++);

    nav.pindahTab(NavigationProvider.tabKasir);
    expect(nav.tab, NavigationProvider.tabKasir);
    expect(notifikasi, 1);

    nav.pindahTab(NavigationProvider.tabLaporan);
    expect(nav.tab, NavigationProvider.tabLaporan);
    expect(notifikasi, 2);
  });

  test('pindah ke tab yang sama tidak memicu notifikasi', () {
    final nav = NavigationProvider();
    var notifikasi = 0;
    nav.addListener(() => notifikasi++);

    nav.pindahTab(NavigationProvider.tabBeranda);
    expect(notifikasi, 0);
    expect(nav.tab, NavigationProvider.tabBeranda);
  });

  test('indeks tab sesuai urutan bottom navigation', () {
    expect(NavigationProvider.tabBeranda, 0);
    expect(NavigationProvider.tabKasir, 1);
    expect(NavigationProvider.tabRiwayat, 2);
    expect(NavigationProvider.tabLaporan, 3);
  });
}
