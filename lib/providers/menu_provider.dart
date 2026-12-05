import 'package:material_ui/material_ui.dart';

import '../../data/models/kategori_menu.dart';
import '../../data/models/menu.dart';
import '../../data/repositories/kategori_menu_repository.dart';
import '../../data/repositories/menu_repository.dart';

/// Sumber data tunggal untuk layar Data Menu dan Kelola Kategori.
class MenuProvider extends ChangeNotifier {
  MenuProvider({
    MenuRepository? menuRepo,
    KategoriMenuRepository? kategoriRepo,
  })  : _menuRepo = menuRepo ?? MenuRepository(),
        _kategoriRepo = kategoriRepo ?? KategoriMenuRepository();

  final MenuRepository _menuRepo;
  final KategoriMenuRepository _kategoriRepo;

  List<Menu> _daftarMenu = [];
  List<KategoriMenu> _daftarKategori = [];
  bool _memuat = false;
  String? _galat;

  List<Menu> get daftarMenu => _daftarMenu;
  List<KategoriMenu> get daftarKategori => _daftarKategori;
  bool get memuat => _memuat;
  String? get galat => _galat;

  /// Ambil ulang menu dan kategori dari database.
  Future<void> muat() async {
    _memuat = true;
    _galat = null;
    notifyListeners();

    try {
      final hasil = await Future.wait([
        _menuRepo.semua(),
        _kategoriRepo.semua(),
      ]);
      _daftarMenu = hasil[0] as List<Menu>;
      _daftarKategori = hasil[1] as List<KategoriMenu>;
    } catch (e) {
      _galat = 'Gagal memuat data: $e';
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }

  /// Menu yang aktif saja (untuk layar kasir nanti).
  List<Menu> get menuAktif => _daftarMenu.where((m) => m.aktif).toList();

  /// Kelompokkan menu per kategori id. Menu tanpa kategori masuk kunci null.
  Map<int?, List<Menu>> get menuPerKategori {
    final hasil = <int?, List<Menu>>{};
    for (final menu in _daftarMenu) {
      hasil.putIfAbsent(menu.kategoriId, () => []).add(menu);
    }
    return hasil;
  }

  String namaKategori(int? kategoriId) {
    if (kategoriId == null) return 'Tanpa kategori';
    for (final kategori in _daftarKategori) {
      if (kategori.id == kategoriId) return kategori.nama;
    }
    return 'Tanpa kategori';
  }

  // ---------------------------------------------------------------------
  // Menu
  // ---------------------------------------------------------------------

  Future<void> tambahMenu(Menu menu) async {
    await _menuRepo.tambah(menu);
    await muat();
  }

  Future<void> ubahMenu(Menu menu) async {
    await _menuRepo.ubah(menu);
    await muat();
  }

  Future<void> setMenuAktif(Menu menu, bool aktif) async {
    await _menuRepo.setAktif(menu.id!, aktif);
    await muat();
  }

  /// Hapus menu. Mengembalikan pesan galat jika tidak boleh dihapus.
  Future<String?> hapusMenu(Menu menu) async {
    final dipakai = await _menuRepo.jumlahDipakai(menu.id!);
    if (dipakai > 0) {
      return 'Menu "${menu.nama}" sudah dipakai transaksi, '
          'jadi tidak bisa dihapus. Nonaktifkan saja.';
    }
    await _menuRepo.hapus(menu.id!);
    await muat();
    return null;
  }

  // ---------------------------------------------------------------------
  // Kategori menu
  // ---------------------------------------------------------------------

  Future<String?> tambahKategori(String nama) async {
    final bersih = nama.trim();
    if (bersih.isEmpty) return 'Nama kategori wajib diisi.';
    if (await _kategoriRepo.namaSudahAda(bersih)) {
      return 'Kategori "$bersih" sudah ada.';
    }
    await _kategoriRepo.tambah(KategoriMenu(nama: bersih));
    await muat();
    return null;
  }

  Future<String?> ubahKategori(KategoriMenu kategori, String namaBaru) async {
    final bersih = namaBaru.trim();
    if (bersih.isEmpty) return 'Nama kategori wajib diisi.';
    if (await _kategoriRepo.namaSudahAda(bersih, kecualiId: kategori.id)) {
      return 'Kategori "$bersih" sudah ada.';
    }
    await _kategoriRepo.ubah(kategori.copyWith(nama: bersih));
    await muat();
    return null;
  }

  Future<String?> hapusKategori(KategoriMenu kategori) async {
    final dipakai = await _kategoriRepo.jumlahMenuDipakai(kategori.id!);
    if (dipakai > 0) {
      return 'Kategori "${kategori.nama}" masih dipakai $dipakai menu. '
          'Pindahkan menu dulu.';
    }
    await _kategoriRepo.hapus(kategori.id!);
    await muat();
    return null;
  }
}
