import 'package:material_ui/material_ui.dart';

import '../data/models/kategori_pengeluaran.dart';
import '../data/models/pengeluaran.dart';
import '../data/repositories/pengeluaran_repository.dart';

/// State layar Pengeluaran: daftar per tanggal, total harian & bulanan.
class PengeluaranProvider extends ChangeNotifier {
  PengeluaranProvider({PengeluaranRepository? repo})
      : _repo = repo ?? PengeluaranRepository();

  final PengeluaranRepository _repo;

  DateTime _tanggal = DateTime.now();
  List<Pengeluaran> _daftarHariIni = [];
  List<Pengeluaran> _daftarBulanIni = [];
  List<KategoriPengeluaran> _kategori = [];
  bool _memuat = false;
  String? _galat;

  DateTime get tanggal => _tanggal;
  List<Pengeluaran> get daftar => _daftarHariIni;
  List<KategoriPengeluaran> get kategori => _kategori;
  bool get memuat => _memuat;
  String? get galat => _galat;

  /// Total pengeluaran pada tanggal terpilih.
  int get totalHari {
    return _daftarHariIni.fold(0, (total, item) => total + item.jumlah);
  }

  /// Total pengeluaran pada bulan tanggal terpilih.
  int get totalBulan {
    return _daftarBulanIni.fold(0, (total, item) => total + item.jumlah);
  }

  String namaKategori(int? kategoriId) {
    if (kategoriId == null) return 'Lain-lain';
    for (final item in _kategori) {
      if (item.id == kategoriId) return item.nama;
    }
    return 'Lain-lain';
  }

  Future<void> ubahTanggal(DateTime tanggal) async {
    _tanggal = tanggal;
    await muat();
  }

  Future<void> muat() async {
    _memuat = true;
    _galat = null;
    notifyListeners();

    try {
      final hasil = await Future.wait([
        _repo.perTanggal(_tanggal),
        _repo.perBulan(_tanggal),
        _repo.semuaKategori(),
      ]);
      _daftarHariIni = hasil[0] as List<Pengeluaran>;
      _daftarBulanIni = hasil[1] as List<Pengeluaran>;
      _kategori = hasil[2] as List<KategoriPengeluaran>;
    } catch (e) {
      _galat = 'Gagal memuat pengeluaran: $e';
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }

  Future<void> tambah(Pengeluaran pengeluaran) async {
    await _repo.tambah(pengeluaran);
    await muat();
  }

  Future<void> ubah(Pengeluaran pengeluaran) async {
    await _repo.ubah(pengeluaran);
    await muat();
  }

  Future<void> hapus(Pengeluaran pengeluaran) async {
    await _repo.hapus(pengeluaran.id!);
    await muat();
  }

  // ---------------------------------------------------------------------
  // Kategori pengeluaran
  // ---------------------------------------------------------------------

  Future<String?> tambahKategori(String nama) async {
    final bersih = nama.trim();
    if (bersih.isEmpty) return 'Nama kategori wajib diisi.';
    if (await _repo.namaKategoriSudahAda(bersih)) {
      return 'Kategori "$bersih" sudah ada.';
    }
    await _repo.tambahKategori(bersih);
    await muat();
    return null;
  }

  Future<String?> ubahKategori(
    KategoriPengeluaran kategori,
    String namaBaru,
  ) async {
    final bersih = namaBaru.trim();
    if (bersih.isEmpty) return 'Nama kategori wajib diisi.';
    if (await _repo.namaKategoriSudahAda(bersih, kecualiId: kategori.id)) {
      return 'Kategori "$bersih" sudah ada.';
    }
    await _repo.ubahKategori(
      KategoriPengeluaran(id: kategori.id, nama: bersih),
    );
    await muat();
    return null;
  }

  Future<String?> hapusKategori(KategoriPengeluaran kategori) async {
    final dipakai = await _repo.jumlahDipakaiKategori(kategori.id!);
    if (dipakai > 0) {
      return 'Kategori "${kategori.nama}" masih dipakai $dipakai pengeluaran.';
    }
    await _repo.hapusKategori(kategori.id!);
    await muat();
    return null;
  }
}
