import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/kasir_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../data/models/detail_transaksi.dart';
import '../../data/models/transaksi.dart';
import '../../data/services/pdf_service.dart';
import '../../providers/profil_provider.dart';
import '../../widgets/keadaan_kosong.dart';
import '../../widgets/tombol_pdf.dart';

/// Nota digital bergaya struk.
/// Modul 9 akan menambahkan simpan PDF dan bagikan.
class NotaScreen extends StatelessWidget {
  final Transaksi transaksi;

  const NotaScreen({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nota')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.jarakBesar),
        children: [
          _struk(context),
          const SizedBox(height: AppSizes.jarakBesar),
          ElevatedButton(
            onPressed: () {
              // Kembali ke kerangka utama (HomeScreen) lalu pindah ke tab
              // Kasir. Jangan pakai pushAndRemoveUntil(..., false) karena
              // itu membuang HomeScreen dan bottom navigation ikut hilang.
              final navigasi = context.read<NavigationProvider>();
              Navigator.of(context).popUntil((route) => route.isFirst);
              navigasi.pindahTab(NavigationProvider.tabKasir);
            },
            child: const Text('Pesanan Baru'),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          TombolPdf(
            namaFile: 'nota_${transaksi.nomor}.pdf',
            buatDokumen: () async {
              final profil = context.read<ProfilProvider>();
              final detail =
                  await context.read<KasirProvider>().detailTransaksi(
                        transaksi.id!,
                      );
              return PdfService().buatNota(
                transaksi: transaksi,
                detail: detail,
                namaWarung: profil.nama,
                alamat: profil.alamat,
                footer: profil.footer,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _struk(BuildContext context) {
    return FutureBuilder<List<DetailTransaksi>>(
      future: context.read<KasirProvider>().detailTransaksi(transaksi.id!),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSizes.jarakBesar),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return KeadaanKosong(
            ikon: Icons.error_outline,
            pesan: 'Gagal memuat nota: ${snapshot.error}',
          );
        }
        final detail = snapshot.data ?? const <DetailTransaksi>[];

        return Container(
          padding: const EdgeInsets.all(AppSizes.jarakBesar),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.watch<ProfilProvider>().nama,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: AppSizes.jarakKecil),
              _teksTengah(formatTanggalJam(transaksi.waktu)),
              _teksTengah(transaksi.nomor),
              _teksTengah(
                transaksi.jenisPesanan == 'bungkus'
                    ? 'Bungkus'
                    : 'Makan di tempat',
              ),
              const Divider(height: AppSizes.jarakBesar * 1.5),
              for (final item in detail) _barisItem(item),
              const Divider(height: AppSizes.jarakBesar * 1.5),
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
              const Divider(height: AppSizes.jarakBesar * 1.5),
              _teksTengah(AppStrings.terimaKasih),
            ],
          ),
        );
      },
    );
  }

  Widget _barisItem(DetailTransaksi item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.namaMenu,
                  style: const TextStyle(color: AppColors.textDark),
                ),
              ),
              Text(formatRupiah(item.subtotal)),
            ],
          ),
          Text(
            '${item.jumlah} x ${formatRupiah(item.hargaSatuan)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (item.catatan != null)
            Text(
              item.catatan!,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.primaryDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) {
    final gaya = TextStyle(
      fontSize: tebal ? 16 : 14,
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
      color: AppColors.textDark,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: gaya),
          const Spacer(),
          Text(nilai, style: gaya),
        ],
      ),
    );
  }

  Widget _teksTengah(String teks) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
