import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Profil warung: nama, alamat, dan teks footer nota.
/// Disimpan di SharedPreferences karena hanya data pengaturan kecil.
class ProfilProvider extends ChangeNotifier {
  static const String _kNama = 'profil_nama';
  static const String _kAlamat = 'profil_alamat';
  static const String _kFooter = 'profil_footer';

  static const String namaBawaan = 'Warung Mie Ayam PU';
  static const String footerBawaan = 'Terima kasih, selamat makan!';

  SharedPreferences? _prefs;

  String _nama = namaBawaan;
  String _alamat = '';
  String _footer = footerBawaan;

  String get nama => _nama;
  String get alamat => _alamat;
  String get footer => _footer;

  /// Muat profil tersimpan (dipanggil sekali saat start).
  Future<void> muat() async {
    _prefs = await SharedPreferences.getInstance();
    _nama = _prefs!.getString(_kNama) ?? namaBawaan;
    _alamat = _prefs!.getString(_kAlamat) ?? '';
    _footer = _prefs!.getString(_kFooter) ?? footerBawaan;
    notifyListeners();
  }

  /// Simpan profil. Nama wajib diisi.
  Future<String?> simpan({
    required String nama,
    required String alamat,
    required String footer,
  }) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) return 'Nama warung wajib diisi.';

    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(_kNama, namaBersih);
    await prefs.setString(_kAlamat, alamat.trim());
    await prefs.setString(
      _kFooter,
      footer.trim().isEmpty ? footerBawaan : footer.trim(),
    );

    _nama = namaBersih;
    _alamat = alamat.trim();
    _footer = footer.trim().isEmpty ? footerBawaan : footer.trim();
    notifyListeners();
    return null;
  }
}
