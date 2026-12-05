import 'package:material_ui/material_ui.dart';

/// Warna, ukuran, dan teks tetap aplikasi.
/// Nilai warna diambil dari DESAIN.md.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFD9531E);
  static const Color primaryDark = Color(0xFF8A2F10);
  static const Color textDark = Color(0xFF3B2A24);
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF2F2F2);
  static const Color pemasukan = Color(0xFF2E7D5B);
  static const Color pengeluaran = Color(0xFFC0392B);
  static const Color aksen = Color(0xFFF2A33A);
  static const Color textSecondary = Color(0xFF5B6770);
}

/// Ukuran yang dipakai berulang agar tampilan konsisten.
class AppSizes {
  AppSizes._();

  static const double radiusKartu = 12;
  static const double radiusTombol = 12;
  static const double radiusChip = 20;
  static const double tinggiTombol = 48;

  static const double jarakKecil = 8;
  static const double jarakSedang = 12;
  static const double jarakBesar = 16;

  /// Di bawah lebar ini layar dianggap HP (satu panel di kasir).
  static const double batasTablet = 700;

  /// Lebar terkecil yang wajib tetap nyaman dipakai.
  static const double lebarMinimal = 320;
}

/// Teks tetap supaya mudah diubah dan konsisten.
class AppStrings {
  AppStrings._();

  static const String namaAplikasi = 'Kasir Warung Mie Ayam PU';
  static const String buatPin = 'Buat PIN';
  static const String masukkanPin = 'Masukkan PIN';
  static const String konfirmasiPin = 'Ulangi PIN';
  static const String pinSalah = 'PIN salah';
  static const String pinTidakSama = 'PIN tidak sama, coba lagi';
  static const String tersimpan = 'Tersimpan';
  static const String terimaKasih = 'Terima kasih';
}
