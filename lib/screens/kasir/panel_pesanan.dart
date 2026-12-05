import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/kasir_provider.dart';
import '../../widgets/baris_item_pesanan.dart';
import '../../widgets/keadaan_kosong.dart';
import 'dialog_kasir.dart';
import 'pembayaran_screen.dart';

/// Panel pesanan: toggle jenis, daftar item, ringkasan, tombol bayar.
/// Dipakai panel kiri kasir dan bottom sheet di HP.
class PanelPesanan extends StatelessWidget {
  final bool tampilkanHeader;

  const PanelPesanan({super.key, this.tampilkanHeader = true});

  Future<void> _ubahCatatan(BuildContext context, int index) async {
    final kasir = context.read<KasirProvider>();
    final item = kasir.item[index];
    final hasil = await tampilkanDialogCatatan(
      context,
      namaMenu: item.menu.nama,
      catatanAwal: item.catatan,
    );
    if (hasil != null) kasir.setCatatan(index, hasil);
  }

  Future<void> _ubahDiskon(BuildContext context) async {
    final kasir = context.read<KasirProvider>();
    final hasil = await tampilkanDialogDiskon(
      context,
      nilaiAwal: kasir.nilaiDiskon,
      jenisAwal: kasir.jenisDiskon,
    );
    if (hasil != null) kasir.setDiskon(hasil.$1, hasil.$2);
  }

  void _lanjutBayar(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PembayaranScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kasir = context.watch<KasirProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tampilkanHeader) _header(context, kasir),
        Expanded(
          child: kasir.kosong
              ? const KeadaanKosong(
                  ikon: Icons.receipt_long_outlined,
                  pesan: 'Belum ada pesanan.\nKetuk menu untuk menambah.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.jarakSedang,
                  ),
                  itemCount: kasir.item.length,
                  itemBuilder: (context, index) {
                    final item = kasir.item[index];
                    return BarisItemPesanan(
                      item: item,
                      index: index,
                      onKurangi: () => kasir.kurangiJumlah(index),
                      onTambah: () => kasir.tambahJumlah(index),
                      onHapus: () => kasir.hapusItem(index),
                      onCatatan: () => _ubahCatatan(context, index),
                    );
                  },
                ),
        ),
        _ringkasan(context, kasir),
      ],
    );
  }

  Widget _header(BuildContext context, KasirProvider kasir) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pesanan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'makan_di_tempat',
                label: Text('Makan di tempat'),
              ),
              ButtonSegment(value: 'bungkus', label: Text('Bungkus')),
            ],
            selected: {kasir.jenisPesanan},
            onSelectionChanged: (pilihan) =>
                kasir.setJenisPesanan(pilihan.first),
            showSelectedIcon: false,
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasan(BuildContext context, KasirProvider kasir) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusKartu),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _baris('Subtotal', formatRupiah(kasir.subtotal)),
          InkWell(
            onTap: () => _ubahDiskon(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Text(
                    'Diskon',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const Icon(Icons.edit, size: 14, color: AppColors.primary),
                  const Spacer(),
                  Text(
                    kasir.nilaiDiskon > 0
                        ? '- ${formatRupiah(kasir.nilaiDiskon)}'
                        : 'Atur',
                    style: TextStyle(
                      color: kasir.nilaiDiskon > 0
                          ? AppColors.pengeluaran
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          // Tampilkan nominal diskon dalam rupiah agar kasir yakin
          // nilai persen sudah dihitung dengan benar.
          if (kasir.jenisDiskon == JenisDiskon.persen && kasir.nilaiDiskon > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Potongan ${formatRupiah(kasir.nilaiDiskon)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                formatRupiah(kasir.total),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.jarakSedang),
          ElevatedButton(
            onPressed: kasir.kosong ? null : () => _lanjutBayar(context),
            child: Text('Bayar (${kasir.totalPorsi} item)'),
          ),
          TextButton(
            onPressed: kasir.kosong ? null : () => kasir.kosongkan(),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(nilai, style: const TextStyle(color: AppColors.textDark)),
        ],
      ),
    );
  }
}
