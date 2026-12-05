import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';

/// Input nominal Rupiah.
/// Pengguna mengetik angka, tampilan otomatis diberi titik ribuan,
/// dan hasil yang dikirim ke luar selalu integer rupiah.
class InputRupiah extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<int>? onChanged;
  final String? Function(int nilai)? validator;
  final bool autofocus;

  const InputRupiah({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.onChanged,
    this.validator,
    this.autofocus = false,
  });

  /// Ubah teks "12.000" menjadi 12000.
  static int bacaNilai(String teks) {
    final angka = teks.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(angka) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: [_RupiahFormatter()],
      decoration: InputDecoration(
        labelText: label,
        prefixText: 'Rp ',
      ),
      onChanged: (teks) {
        if (onChanged != null) onChanged!(bacaNilai(teks));
      },
      validator: (teks) {
        final nilai = bacaNilai(teks ?? '');
        if (validator != null) return validator!(nilai);
        return nilai <= 0 ? 'Nominal harus lebih dari 0' : null;
      },
    );
  }
}

/// Formatter: buang semua non-angka, lalu format dengan titik ribuan.
class _RupiahFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final angka = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (angka.isEmpty) {
      return const TextEditingValue();
    }
    // Batasi agar tidak overflow integer.
    final nilai = int.tryParse(angka);
    if (nilai == null) return oldValue;

    final teks = formatAngka(nilai);
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}
