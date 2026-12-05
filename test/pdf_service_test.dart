import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kasir_mie_ayam/data/models/detail_transaksi.dart';
import 'package:kasir_mie_ayam/data/models/laporan.dart';
import 'package:kasir_mie_ayam/data/models/transaksi.dart';
import 'package:kasir_mie_ayam/data/services/pdf_service.dart';

/// Memastikan PDF benar-benar terbentuk (bukan kosong) tanpa membuka UI.
void main() {
  // PDF dibangun lazy: isi dokumen baru dieksekusi saat save(),
  // jadi locale id_ID harus siap sebelum itu.
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final transaksi = Transaksi(
    id: 1,
    nomor: 'TRX-20261130-001',
    waktu: DateTime(2026, 11, 30, 12, 30),
    jenisPesanan: 'bungkus',
    subtotal: 16000,
    diskon: 1000,
    total: 15000,
    bayar: 20000,
    kembalian: 5000,
    metodeBayar: 'tunai',
  );

  const detail = [
    DetailTransaksi(
      transaksiId: 1,
      menuId: 1,
      namaMenu: 'Mie Ayam',
      hargaSatuan: 12000,
      jumlah: 1,
      subtotal: 12000,
      catatan: 'tanpa mie',
    ),
    DetailTransaksi(
      transaksiId: 1,
      menuId: 6,
      namaMenu: 'Es Teh',
      hargaSatuan: 4000,
      jumlah: 1,
      subtotal: 4000,
    ),
  ];

  test('PDF nota terbentuk dan berukuran wajar', () async {
    final doc = await PdfService().buatNota(
      transaksi: transaksi,
      detail: detail,
      namaWarung: 'Warung Mie Ayam PU',
      alamat: 'Jl. Contoh No. 1',
      footer: 'Terima kasih',
    );

    final bytes = await doc.save();
    expect(bytes.length, greaterThan(1000));
    // Header PDF standar.
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('PDF laporan terbentuk dengan tabel menu dan pengeluaran', () async {
    const ringkasan = RingkasanLaporan(
      pemasukan: 150000,
      pengeluaran: 40000,
      jumlahTransaksi: 5,
      jumlahPorsi: 12,
      menuTerlaris: [
        PenjualanMenu(namaMenu: 'Mie Ayam', porsi: 8, total: 96000),
      ],
      pengeluaranPerKategori: [
        PengeluaranKategori(namaKategori: 'Bahan Baku', total: 40000),
      ],
    );

    final doc = await PdfService().buatLaporan(
      ringkasan: ringkasan,
      dari: DateTime(2026, 11, 1),
      sampai: DateTime(2026, 11, 30),
      namaWarung: 'Warung Mie Ayam PU',
    );

    final bytes = await doc.save();
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('PDF laporan dengan periode kosong tetap terbentuk', () async {
    final doc = await PdfService().buatLaporan(
      ringkasan: RingkasanLaporan.kosong,
      dari: DateTime(2026, 11, 1),
      sampai: DateTime(2026, 11, 30),
      namaWarung: 'Warung Mie Ayam PU',
    );

    final bytes = await doc.save();
    expect(bytes.length, greaterThan(1000));
  });
}
