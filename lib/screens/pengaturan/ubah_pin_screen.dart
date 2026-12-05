import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/pin_entry.dart';

/// Layar ubah PIN: PIN lama -> PIN baru -> ulangi PIN baru.
class UbahPinScreen extends StatefulWidget {
  const UbahPinScreen({super.key});

  @override
  State<UbahPinScreen> createState() => _UbahPinScreenState();
}

enum _Tahap { pinLama, pinBaru, konfirmasi }

class _UbahPinScreenState extends State<UbahPinScreen> {
  static const int _panjangPin = 4;

  _Tahap _tahap = _Tahap.pinLama;
  String _pinLama = '';
  String _pinBaru = '';
  String _input = '';
  String? _pesanGalat;

  String get _judul {
    switch (_tahap) {
      case _Tahap.pinLama:
        return 'Masukkan PIN lama';
      case _Tahap.pinBaru:
        return 'PIN baru';
      case _Tahap.konfirmasi:
        return 'Ulangi PIN baru';
    }
  }

  void _ketikAngka(String angka) {
    if (_input.length >= _panjangPin) return;
    setState(() {
      _pesanGalat = null;
      _input += angka;
    });
    if (_input.length == _panjangPin) _proses();
  }

  void _hapus() {
    if (_input.isEmpty) return;
    setState(() {
      _pesanGalat = null;
      _input = _input.substring(0, _input.length - 1);
    });
  }

  Future<void> _proses() async {
    final auth = context.read<AuthProvider>();

    switch (_tahap) {
      case _Tahap.pinLama:
        // Periksa PIN lama tanpa menandai sesi login.
        final benar = auth.verifikasiPin(_input);
        if (!benar) {
          HapticFeedback.mediumImpact();
          setState(() {
            _pesanGalat = AppStrings.pinSalah;
            _input = '';
          });
          return;
        }
        setState(() {
          _pinLama = _input;
          _input = '';
          _tahap = _Tahap.pinBaru;
        });

      case _Tahap.pinBaru:
        if (_input.length != _panjangPin) return;
        setState(() {
          _pinBaru = _input;
          _input = '';
          _tahap = _Tahap.konfirmasi;
        });

      case _Tahap.konfirmasi:
        if (_input != _pinBaru) {
          HapticFeedback.mediumImpact();
          setState(() {
            _pesanGalat = AppStrings.pinTidakSama;
            _input = '';
            _pinBaru = '';
            _tahap = _Tahap.pinBaru;
          });
          return;
        }
        final berhasil = await auth.ubahPin(_pinLama, _pinBaru);
        if (!mounted) return;
        if (!berhasil) {
          setState(() {
            _pesanGalat = AppStrings.pinSalah;
            _input = '';
            _tahap = _Tahap.pinLama;
          });
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN berhasil diubah')),
        );
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah PIN')),
      body: PinEntryScaffold(
        judul: _judul,
        pesanGalat: _pesanGalat,
        jumlahTerisi: _input.length,
        onDigit: _ketikAngka,
        onHapus: _hapus,
      ),
    );
  }
}
