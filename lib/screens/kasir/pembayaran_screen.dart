import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/kasir_provider.dart';
import '../../widgets/input_rupiah.dart';
import 'nota_screen.dart';

/// Layar pembayaran: pilih metode, input uang diterima, kembalian otomatis.
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key});

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  String _metode = 'tunai';
  final TextEditingController _bayarController = TextEditingController();
  int _bayar = 0;
  bool _memproses = false;

  /// Nominal cepat untuk uang tunai.
  static const List<int> _nominalCepat = [10000, 20000, 50000, 100000];

  @override
  void dispose() {
    _bayarController.dispose();
    super.dispose();
  }

  void _setBayar(int nilai) {
    _bayarController.text = nilai <= 0 ? '' : formatAngka(nilai);
    setState(() => _bayar = nilai);
  }

  Future<void> _selesaikan(KasirProvider kasir) async {
    final total = kasir.total;
    final bayarAkhir = _metode == 'tunai' ? _bayar : total;

    // Tolak jika uang tunai kurang dari total.
    if (bayarAkhir < total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uang diterima masih kurang')),
      );
      return;
    }

    setState(() => _memproses = true);
    try {
      final transaksi = await kasir.simpanTransaksi(
        bayar: bayarAkhir,
        metodeBayar: _metode,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => NotaScreen(transaksi: transaksi)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _memproses = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan transaksi: $e')),
      );
    }
  }

  /// Kartu kembalian: hijau jika cukup, merah jika uang kurang.
  Widget _kartuKembalian(bool uangKurang, int kembalian) {
    final warna =
        uangKurang ? AppColors.pengeluaran : AppColors.pemasukan;
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Row(
        children: [
          Text(
            uangKurang ? 'Uang kurang' : 'Kembalian',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: warna,
            ),
          ),
          const Spacer(),
          Text(
            formatRupiah(uangKurang ? -kembalian : kembalian),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kasir = context.watch<KasirProvider>();
    final total = kasir.total;
    final kembalian = (_metode == 'tunai' ? _bayar : total) - total;
    final uangKurang = _metode == 'tunai' && _bayar < total;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.jarakBesar),
        children: [
          const Text(
            'Total tagihan',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(total),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSizes.jarakBesar),
          const Text(
            'Metode pembayaran',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'tunai',
                label: Text('Tunai'),
                icon: Icon(Icons.payments_outlined, size: 18),
              ),
              ButtonSegment(
                value: 'qris',
                label: Text('QRIS'),
                icon: Icon(Icons.qr_code, size: 18),
              ),
              ButtonSegment(
                value: 'transfer',
                label: Text('Transfer'),
                icon: Icon(Icons.account_balance_outlined, size: 18),
              ),
            ],
            selected: {_metode},
            showSelectedIcon: false,
            onSelectionChanged: (pilihan) {
              setState(() {
                _metode = pilihan.first;
                if (_metode != 'tunai') {
                  _bayarController.clear();
                  _bayar = 0;
                }
              });
            },
          ),
          const SizedBox(height: AppSizes.jarakBesar),
          if (_metode == 'tunai') ...[
            InputRupiah(
              controller: _bayarController,
              label: 'Uang diterima',
              onChanged: (nilai) => setState(() => _bayar = nilai),
            ),
            const SizedBox(height: AppSizes.jarakKecil),
            Wrap(
              spacing: AppSizes.jarakKecil,
              runSpacing: AppSizes.jarakKecil,
              children: [
                ActionChip(
                  label: const Text('Uang pas'),
                  onPressed: () => _setBayar(total),
                  backgroundColor: AppColors.cardBackground,
                ),
                for (final nominal in _nominalCepat)
                  ActionChip(
                    label: Text(formatAngka(nominal)),
                    onPressed: () => _setBayar(nominal),
                    backgroundColor: AppColors.cardBackground,
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            _kartuKembalian(uangKurang, kembalian),
          ] else
            Container(
              padding: const EdgeInsets.all(AppSizes.jarakBesar),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: AppSizes.jarakSedang),
                  Expanded(
                    child: Text(
                      'Pelanggan membayar via '
                      '${_metode == 'qris' ? 'QRIS' : 'Transfer'} sebesar '
                      '${formatRupiah(total)}.',
                      style: const TextStyle(color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSizes.jarakBesar * 1.5),
          ElevatedButton(
            onPressed: (_memproses || uangKurang || kasir.kosong)
                ? null
                : () => _selesaikan(kasir),
            child: _memproses
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Selesaikan Transaksi'),
          ),
        ],
      ),
    );
  }
}
