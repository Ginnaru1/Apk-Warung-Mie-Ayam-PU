import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan PIN sebagai hash (bukan PIN polos) dan status login.
/// PIN dipakai untuk membuka aplikasi.
class AuthProvider extends ChangeNotifier {
  static const String _kunciHash = 'pin_hash';
  static const String _kunciSalt = 'pin_salt';

  SharedPreferences? _prefs;

  String? _hashPin;
  String? _saltPin;
  bool _sudahLogin = false;

  /// Sudah pernah membuat PIN atau belum.
  bool get sudahPunyaPin => _hashPin != null && _saltPin != null;

  /// Apakah pengguna sudah lolos layar PIN pada sesi ini.
  bool get sudahLogin => _sudahLogin;

  /// Muat data PIN dari penyimpanan lokal. Dipanggil sekali saat start.
  Future<void> muat() async {
    _prefs = await SharedPreferences.getInstance();
    _hashPin = _prefs!.getString(_kunciHash);
    _saltPin = _prefs!.getString(_kunciSalt);
    notifyListeners();
  }

  /// Buat PIN pertama kali.
  Future<void> buatPin(String pin) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final salt = _buatSalt();

    // PIN tidak pernah disimpan polos: simpan sha256(salt + PIN).
    final hash = _hash(salt, pin);
    await prefs.setString(_kunciSalt, salt);
    await prefs.setString(_kunciHash, hash);

    _saltPin = salt;
    _hashPin = hash;
    _sudahLogin = true;
    notifyListeners();
  }

  /// Cocokkan PIN yang diketik dengan hash tersimpan.
  bool verifikasiPin(String pin) {
    final salt = _saltPin;
    final hash = _hashPin;
    if (salt == null || hash == null) return false;

    final cocok = _hash(salt, pin) == hash;
    if (cocok) {
      _sudahLogin = true;
      notifyListeners();
    }
    return cocok;
  }

  /// Ubah PIN: PIN lama harus benar.
  Future<bool> ubahPin(String pinLama, String pinBaru) async {
    final salt = _saltPin;
    final hash = _hashPin;
    if (salt == null || hash == null) return false;
    if (_hash(salt, pinLama) != hash) return false;

    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final saltBaru = _buatSalt();
    final hashBaru = _hash(saltBaru, pinBaru);
    await prefs.setString(_kunciSalt, saltBaru);
    await prefs.setString(_kunciHash, hashBaru);

    _saltPin = saltBaru;
    _hashPin = hashBaru;
    _sudahLogin = true;
    notifyListeners();
    return true;
  }

  /// Keluar dari sesi (PIN diminta lagi).
  void keluar() {
    _sudahLogin = false;
    notifyListeners();
  }

  /// Salt acak 16 byte dalam bentuk base64.
  String _buatSalt() {
    final acak = Random.secure();
    final bytes = List<int>.generate(16, (_) => acak.nextInt(256));
    return base64Encode(bytes);
  }

  String _hash(String salt, String pin) {
    return sha256.convert(utf8.encode('$salt$pin')).toString();
  }
}
