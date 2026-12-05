import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'dart:io';



/// Aksi PDF: pratinjau/cetak dan bagikan.
/// Memakai `printing` untuk pratinjau & cetak, `share_plus` untuk berbagi file.
class PdfAksi {
  /// Pratinjau PDF lalu bisa dicetak/dibagikan lewat dialog sistem.
  static Future<void> pratinjau(
    BuildContext context,
    Future<dynamic> docFuture,
    String namaFile,
  ) async {
    try {
      final doc = await docFuture;
      if (!context.mounted) return;
      await Printing.layoutPdf(
        name: namaFile,
        onLayout: (format) async => doc.save(),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat PDF: $e')),
      );
    }
  }

  /// Simpan PDF ke folder sementara lalu bagikan (WhatsApp, Drive, dll).
  static Future<void> bagikan(
    BuildContext context,
    Future<dynamic> docFuture,
    String namaFile,
  ) async {
    try {
      final doc = await docFuture;
      final bytes = await doc.save();
      final folder = await getTemporaryDirectory();
      final file = File(p.join(folder.path, namaFile));
      await file.writeAsBytes(bytes);

      if (!context.mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: namaFile,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membagikan PDF: $e')),
      );
    }
  }
}

/// Tombol simpan/cetak dan bagikan untuk sebuah PDF.
class TombolPdf extends StatelessWidget {
  final Future<dynamic> Function() buatDokumen;
  final String namaFile;

  const TombolPdf({
    super.key,
    required this.buatDokumen,
    required this.namaFile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () =>
                PdfAksi.pratinjau(context, buatDokumen(), namaFile),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Simpan PDF'),
          ),
        ),
        const SizedBox(width: AppSizes.jarakKecil),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () =>
                PdfAksi.bagikan(context, buatDokumen(), namaFile),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Bagikan'),
          ),
        ),
      ],
    );
  }
}
