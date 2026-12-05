import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/format.dart';
import '../models/detail_transaksi.dart';
import '../models/laporan.dart';
import '../models/transaksi.dart';

/// Membuat PDF nota (struk) dan PDF laporan laba rugi.
/// Memakai paket `pdf`; file disimpan/dibagikan oleh layar pemanggil.
class PdfService {
  /// PDF nota bergaya struk, ukuran kertas kecil seperti printer thermal.
  Future<pw.Document> buatNota({
    required Transaksi transaksi,
    required List<DetailTransaksi> detail,
    required String namaWarung,
    required String alamat,
    required String footer,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Center(
              child: pw.Text(
                namaWarung,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            if (alamat.isNotEmpty)
              pw.Center(
                child: pw.Text(alamat, style: const pw.TextStyle(fontSize: 8)),
              ),
            pw.SizedBox(height: 6),
            _baris('No', transaksi.nomor),
            _baris('Waktu', formatTanggalJam(transaksi.waktu)),
            _baris(
              'Jenis',
              transaksi.jenisPesanan == 'bungkus'
                  ? 'Bungkus'
                  : 'Makan di tempat',
            ),
            pw.Divider(),
            for (final item in detail) ...[
              pw.Text(item.namaMenu, style: const pw.TextStyle(fontSize: 9)),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '  ${item.jumlah} x ${formatRupiah(item.hargaSatuan)}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    formatRupiah(item.subtotal),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              if (item.catatan != null)
                pw.Text(
                  '  * ${item.catatan}',
                  style: pw.TextStyle(
                    fontSize: 7,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
            ],
            pw.Divider(),
            _baris('Subtotal', formatRupiah(transaksi.subtotal)),
            if (transaksi.diskon > 0)
              _baris('Diskon', '- ${formatRupiah(transaksi.diskon)}'),
            _baris(
              'Total',
              formatRupiah(transaksi.total),
              tebal: true,
            ),
            _baris('Bayar', formatRupiah(transaksi.bayar)),
            _baris('Kembalian', formatRupiah(transaksi.kembalian)),
            _baris(
              'Metode',
              transaksi.metodeBayar == 'tunai'
                  ? 'Tunai'
                  : transaksi.metodeBayar == 'qris'
                      ? 'QRIS'
                      : 'Transfer',
            ),
            pw.Divider(),
            pw.Center(
              child: pw.Text(footer, style: const pw.TextStyle(fontSize: 8)),
            ),
          ],
        ),
      ),
    );

    return doc;
  }

  /// PDF laporan laba rugi satu periode (A4).
  Future<pw.Document> buatLaporan({
    required RingkasanLaporan ringkasan,
    required DateTime dari,
    required DateTime sampai,
    required String namaWarung,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Laporan Laba Rugi',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(namaWarung),
                pw.Text(
                  'Periode ${formatTanggal(dari)} s/d ${formatTanggal(sampai)}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          _ringkasan(ringkasan),
          pw.SizedBox(height: 16),
          pw.Text(
            'Penjualan per Menu',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          if (ringkasan.menuTerlaris.isEmpty)
            pw.Text('Tidak ada penjualan pada periode ini.')
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Menu', 'Porsi', 'Total'],
              data: [
                for (final item in ringkasan.menuTerlaris)
                  [item.namaMenu, '${item.porsi}', formatRupiah(item.total)],
              ],
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
              },
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Pengeluaran per Kategori',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          if (ringkasan.pengeluaranPerKategori.isEmpty)
            pw.Text('Tidak ada pengeluaran pada periode ini.')
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Kategori', 'Total'],
              data: [
                for (final item in ringkasan.pengeluaranPerKategori)
                  [item.namaKategori, formatRupiah(item.total)],
              ],
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
              },
            ),
        ],
      ),
    );

    return doc;
  }

  pw.Widget _ringkasan(RingkasanLaporan ringkasan) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        children: [
          _baris('Pemasukan', formatRupiah(ringkasan.pemasukan)),
          _baris('Pengeluaran', formatRupiah(ringkasan.pengeluaran)),
          _baris(
            ringkasan.laba >= 0 ? 'Laba' : 'Rugi',
            formatRupiah(ringkasan.laba.abs()),
            tebal: true,
          ),
          _baris('Jumlah transaksi', '${ringkasan.jumlahTransaksi}'),
          _baris(
            'Rata-rata per transaksi',
            formatRupiah(ringkasan.rataRataPerTransaksi),
          ),
          _baris('Jumlah porsi', '${ringkasan.jumlahPorsi}'),
        ],
      ),
    );
  }

  pw.Widget _baris(String label, String nilai, {bool tebal = false}) {
    final gaya = pw.TextStyle(
      fontSize: 9,
      fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [pw.Text(label, style: gaya), pw.Text(nilai, style: gaya)],
      ),
    );
  }
}
