import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasir_mie_ayam/core/format.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('rupiah memakai titik ribuan tanpa desimal', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(12000), 'Rp12.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });

  test('tanggal memakai format dd/MM/yyyy', () {
    expect(formatTanggal(DateTime(2026, 11, 30)), '30/11/2026');
  });
}
