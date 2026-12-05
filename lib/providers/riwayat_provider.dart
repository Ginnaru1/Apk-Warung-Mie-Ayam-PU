import 'package:material_ui/material_ui.dart';

import '../data/models/detail_transaksi.dart';
import '../data/models/riwayat_item.dart';
import '../data/models/transaksi.dart';
import '../data/repositories/transaksi_repository.dart';

/// State layar Riwayat transaksi.
class RiwayatProvider extends ChangeNotifier {
  RiwayatProvider({TransaksiRepository? repo})
      : _repo = repo ?? TransaksiRepository();

  final TransaksiRepository _repo;

  DateTime _tanggal = DateTime.now();
  String _kataKunci = '';
  List<RiwayatItem> _daftar = [];
  bool _memuat = false;
  String? _galat;

  DateTime get tanggal => _tanggal;
  String get kataKunci => _kataKunci;
  bool get memuat => _memuat;
  String? get galat => _galat;

  /// Daftar setelah disaring pencarian nomor transaksi.
  List<RiwayatItem> get daftar {
    if (_kataKunci.isEmpty) return _daftar;
    final kunci = _kataKunci.toLowerCase();
    return _daftar
        .where((item) => item.transaksi.nomor.toLowerCase().contains(kunci))
        .toList();
  }

  /// Total pemasukan hari itu; transaksi batal tidak dihitung.
  int get totalSelesai {
    return daftar
        .where((item) => !item.transaksi.dibatalkan)
        .fold(0, (total, item) => total + item.transaksi.total);
  }

  Future<void> ubahTanggal(DateTime tanggal) async {
    _tanggal = tanggal;
    await muat();
  }

  void setKataKunci(String kata) {
    _kataKunci = kata;
    notifyListeners();
  }

  Future<void> muat() async {
    _memuat = true;
    _galat = null;
    notifyListeners();

    try {
      _daftar = await _repo.perTanggalDenganJumlah(_tanggal);
    } catch (e) {
      _galat = 'Gagal memuat riwayat: $e';
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }

  /// Detail item satu transaksi.
  Future<List<DetailTransaksi>> detail(int transaksiId) {
    return _repo.detail(transaksiId);
  }

  /// Batalkan transaksi dengan alasan. Mengembalikan pesan galat bila gagal.
  Future<String?> batalkan(Transaksi transaksi, String alasan) async {
    final bersih = alasan.trim();
    if (bersih.isEmpty) return 'Alasan pembatalan wajib diisi.';
    if (transaksi.dibatalkan) return 'Transaksi ini sudah dibatalkan.';

    await _repo.batalkan(transaksi.id!, bersih);
    await muat();
    return null;
  }
}
