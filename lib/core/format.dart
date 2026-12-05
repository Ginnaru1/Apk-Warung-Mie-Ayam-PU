import 'package:intl/intl.dart';

/// Format angka dan tanggal sesuai aturan proyek.
/// Semua uang disimpan sebagai integer rupiah, jadi tidak ada desimal.

/// Ubah 12000 menjadi "Rp12.000".
String formatRupiah(int nilai) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  return formatter.format(nilai);
}

/// Ubah 12000 menjadi "12.000" (tanpa "Rp"), dipakai di input.
String formatAngka(int nilai) {
  final formatter = NumberFormat.decimalPattern('id_ID');
  return formatter.format(nilai);
}

/// Format tanggal Indonesia: 30/11/2026.
String formatTanggal(DateTime tanggal) {
  return DateFormat('dd/MM/yyyy', 'id_ID').format(tanggal);
}

/// Format tanggal + jam: 30/11/2026 14:05.
String formatTanggalJam(DateTime tanggal) {
  return DateFormat('dd/MM/yyyy HH:mm', 'id_ID').format(tanggal);
}

/// Format jam saja: 14:05.
String formatJam(DateTime tanggal) {
  return DateFormat('HH:mm', 'id_ID').format(tanggal);
}

/// Nama hari dan tanggal panjang: Senin, 30 November 2026.
String formatTanggalPanjang(DateTime tanggal) {
  return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(tanggal);
}

/// Bulan dan tahun: November 2026.
String formatBulanTahun(DateTime tanggal) {
  return DateFormat('MMMM yyyy', 'id_ID').format(tanggal);
}

/// Tanggal pendek untuk sumbu grafik: 30/11.
String formatTanggalSingkat(DateTime tanggal) {
  return DateFormat('dd/MM', 'id_ID').format(tanggal);
}
