import 'package:material_ui/material_ui.dart';

import '../data/models/laporan.dart';
import '../data/repositories/laporan_repository.dart';

/// Data Dashboard: ringkasan hari ini, ringkasan bulan ini, grafik 7 hari.
class DashboardProvider extends ChangeNotifier {
  DashboardProvider({LaporanRepository? repo})
      : _repo = repo ?? LaporanRepository();

  final LaporanRepository _repo;

  RingkasanLaporan _hariIni = RingkasanLaporan.kosong;
  RingkasanLaporan _bulanIni = RingkasanLaporan.kosong;
  List<TitikHarian> _grafik = [];
  bool _memuat = false;
  String? _galat;

  RingkasanLaporan get hariIni => _hariIni;
  RingkasanLaporan get bulanIni => _bulanIni;
  List<TitikHarian> get grafik => _grafik;
  bool get memuat => _memuat;
  String? get galat => _galat;

  Future<void> muat() async {
    _memuat = true;
    _galat = null;
    notifyListeners();

    try {
      final sekarang = DateTime.now();
      final awalBulan = DateTime(sekarang.year, sekarang.month, 1);
      final akhirBulan = DateTime(sekarang.year, sekarang.month + 1, 0);

      final hasil = await Future.wait([
        _repo.ringkasan(sekarang, sekarang),
        _repo.ringkasan(awalBulan, akhirBulan),
        _repo.harianTerakhir(7),
      ]);

      _hariIni = hasil[0] as RingkasanLaporan;
      _bulanIni = hasil[1] as RingkasanLaporan;
      _grafik = hasil[2] as List<TitikHarian>;
    } catch (e) {
      _galat = 'Gagal memuat beranda: $e';
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }
}
