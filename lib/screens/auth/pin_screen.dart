import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/pin_entry.dart';

/// Layar "Masukkan PIN" untuk membuka aplikasi.
class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  static const int _panjangPin = 4;

  String _pin = '';
  String? _pesanGalat;

  void _ketikAngka(String angka) {
    if (_pin.length >= _panjangPin) return;
    setState(() {
      _pesanGalat = null;
      _pin += angka;
    });
    if (_pin.length == _panjangPin) {
      _periksaPin();
    }
  }

  void _hapus() {
    if (_pin.isEmpty) return;
    setState(() {
      _pesanGalat = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  void _periksaPin() {
    final auth = context.read<AuthProvider>();
    final cocok = auth.verifikasiPin(_pin);
    if (!cocok) {
      // PIN salah: getar kecil, tampilkan pesan merah, kosongkan input.
      HapticFeedback.mediumImpact();
      setState(() {
        _pesanGalat = AppStrings.pinSalah;
        _pin = '';
      });
      return;
    }

    // verifikasiPin menandai sesi login; gerbang di app.dart
    // otomatis menampilkan beranda tanpa perlu navigasi manual.
  }

  @override
  Widget build(BuildContext context) {
    return PinEntryScaffold(
      judul: AppStrings.masukkanPin,
      pesanGalat: _pesanGalat,
      jumlahTerisi: _pin.length,
      onDigit: _ketikAngka,
      onHapus: _hapus,
    );
  }
}
