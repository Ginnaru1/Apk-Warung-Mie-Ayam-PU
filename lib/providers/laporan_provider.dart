import 'package:material_ui/material_ui.dart';

import '../data/models/laporan.dart';
import '../data/repositories/laporan_repository.dart';


/// State layar Laporan: periode terpilih dan ringkasan hasil hitung.
class LaporanProvider extends ChangeNotifier {
  LaporanProvider({LaporanRepository? repo})
      : _repo = repo ?? LaporanRepository();

  final LaporanRepository _repo;

  PeriodeLaporan _periode = PeriodeLaporan.hariIni;
  DateTime _dari = DateTime.now();
  DateTime _sampai = DateTime.now();
  RingkasanLaporan _ringkasan = RingkasanLaporan.kosong;
  List<TitikHarian> _grafik = [];
  bool _memuat = false;
  String? _galat;

  PeriodeLaporan get periode => _periode;
  DateTime get dari => _dari;
  DateTime get sampai => _sampai;
  RingkasanLaporan get ringkasan => _ringkasan;

  /// Data grafik pemasukan vs pengeluaran per hari pada periode terpilih.
  List<TitikHarian> get grafik => _grafik;
  bool get memuat => _memuat;
  String? get galat => _galat;

  Future<void> pilihHariIni() async {
    final sekarang = DateTime.now();
    _periode = PeriodeLaporan.hariIni;
    _dari = sekarang;
    _sampai = sekarang;
    await muat();
  }

  Future<void> pilihBulanIni() async {
    final sekarang = DateTime.now();
    _periode = PeriodeLaporan.bulanIni;
    _dari = DateTime(sekarang.year, sekarang.month, 1);
    _sampai = DateTime(sekarang.year, sekarang.month + 1, 0);
    await muat();
  }

  Future<void> pilihRentang(DateTime dari, DateTime sampai) async {
    _periode = PeriodeLaporan.rentang;
    // Pastikan urutan benar walau pengguna memilih terbalik.
    _dari = dari.isAfter(sampai) ? sampai : dari;
    _sampai = dari.isAfter(sampai) ? dari : sampai;
    await muat();
  }

  Future<void> muat() async {
    _memuat = true;
    _galat = null;
    notifyListeners();

    try {
      _ringkasan = await _repo.ringkasan(_dari, _sampai);
      _grafik = await _repo.harianPadaRentang(_dari, _sampai);
    } catch (e) {
      _galat = 'Gagal menghitung laporan: $e';
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }
}
