import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/pin_entry.dart';

/// Layar "Buat PIN" saat aplikasi pertama kali dipakai.
/// PIN diminta dua kali: pertama isi, kedua konfirmasi.
class BuatPinScreen extends StatefulWidget {
  const BuatPinScreen({super.key});

  @override
  State<BuatPinScreen> createState() => _BuatPinScreenState();
}

class _BuatPinScreenState extends State<BuatPinScreen> {
  static const int _panjangPin = 4;

  String _pinPertama = '';
  String _pinSekarang = '';
  bool _tahapKonfirmasi = false;
  String? _pesanGalat;
  bool _sedangSimpan = false;

  void _ketikAngka(String angka) {
    if (_sedangSimpan || _pinSekarang.length >= _panjangPin) return;
    setState(() {
      _pesanGalat = null;
      _pinSekarang += angka;
    });
    if (_pinSekarang.length == _panjangPin) {
      _prosesLengkap();
    }
  }

  void _hapus() {
    if (_sedangSimpan || _pinSekarang.isEmpty) return;
    setState(() {
      _pesanGalat = null;
      _pinSekarang = _pinSekarang.substring(0, _pinSekarang.length - 1);
    });
  }

  Future<void> _prosesLengkap() async {
    if (!_tahapKonfirmasi) {
      // Tahap 1: simpan sementara, minta ulang untuk konfirmasi.
      setState(() {
        _pinPertama = _pinSekarang;
        _pinSekarang = '';
        _tahapKonfirmasi = true;
      });
      return;
    }

    // Tahap 2: pastikan kedua PIN sama.
    if (_pinSekarang != _pinPertama) {
      HapticFeedback.mediumImpact();
      setState(() {
        _pesanGalat = AppStrings.pinTidakSama;
        _pinSekarang = '';
        _pinPertama = '';
        _tahapKonfirmasi = false;
      });
      return;
    }

    setState(() => _sedangSimpan = true);
    await context.read<AuthProvider>().buatPin(_pinSekarang);
    // buatPin menandai sesi login; gerbang di app.dart otomatis
    // berpindah ke beranda, jadi tidak perlu navigasi manual di sini.
  }

  @override
  Widget build(BuildContext context) {
    return PinEntryScaffold(
      judul: _tahapKonfirmasi ? AppStrings.konfirmasiPin : AppStrings.buatPin,
      pesanGalat: _pesanGalat,
      jumlahTerisi: _pinSekarang.length,
      onDigit: _ketikAngka,
      onHapus: _hapus,
    );
  }
}
