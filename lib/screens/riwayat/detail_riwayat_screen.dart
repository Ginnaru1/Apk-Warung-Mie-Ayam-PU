import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/models/detail_transaksi.dart';
import '../../data/models/transaksi.dart';
import '../../data/repositories/transaksi_repository.dart';
import '../../providers/riwayat_provider.dart';
import '../../widgets/keadaan_kosong.dart';
import '../../widgets/kartu_detail_transaksi.dart';
import '../kasir/nota_screen.dart';

/// Detail satu transaksi + aksi cetak ulang nota dan batalkan transaksi.
class DetailRiwayatScreen extends StatefulWidget {
  final int transaksiId;

  const DetailRiwayatScreen({super.key, required this.transaksiId});

  @override
  State<DetailRiwayatScreen> createState() => _DetailRiwayatScreenState();
}

class _DetailRiwayatScreenState extends State<DetailRiwayatScreen> {
  Transaksi? _transaksi;
  List<DetailTransaksi> _detail = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final repo = TransaksiRepository();
    final transaksi = await repo.cariById(widget.transaksiId);
    final detail = await repo.detail(widget.transaksiId);
    if (!mounted) return;
    setState(() {
      _transaksi = transaksi;
      _detail = detail;
      _memuat = false;
    });
  }

  Future<void> _batalkan() async {
    final transaksi = _transaksi!;
    // Ambil provider sebelum dialog supaya tidak memakai BuildContext
    // setelah celah async.
    final provider = context.read<RiwayatProvider>();
    final alasanController = TextEditingController();

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Transaksi?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaksi ${transaksi.nomor} akan ditandai batal '
                'dan tidak dihitung di laporan.'),
            const SizedBox(height: AppSizes.jarakSedang),
            TextField(
              controller: alasanController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Alasan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pengeluaran,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Batalkan Transaksi'),
          ),
        ],
      ),
    );

    if (setuju != true) {
      alasanController.dispose();
      return;
    }

    // Ambil teks alasan lalu lepaskan controller sebelum await.
    final alasan = alasanController.text;
    alasanController.dispose();

    final pesan = await provider.batalkan(transaksi, alasan);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan ?? 'Transaksi dibatalkan')),
    );
    if (pesan == null) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final transaksi = _transaksi;
    if (transaksi == null) {
      return const Scaffold(
        body: KeadaanKosong(
          ikon: Icons.error_outline,
          pesan: 'Transaksi tidak ditemukan',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(transaksi.nomor)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.jarakBesar),
        children: [
          if (transaksi.dibatalkan) BannerBatal(transaksi: transaksi),
          KartuInfoTransaksi(transaksi: transaksi),
          const SizedBox(height: AppSizes.jarakSedang),
          KartuItemTransaksi(
            transaksi: transaksi,
            detail: _detail,
          ),
          const SizedBox(height: AppSizes.jarakBesar),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NotaScreen(transaksi: transaksi),
                ),
              );
            },
            icon: const Icon(Icons.print_outlined),
            label: const Text('Cetak Ulang Nota'),
          ),
          const SizedBox(height: AppSizes.jarakKecil),
          if (!transaksi.dibatalkan)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.pengeluaran,
                side: const BorderSide(color: AppColors.pengeluaran),
              ),
              onPressed: _batalkan,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Batalkan Transaksi'),
            ),
        ],
      ),
    );
  }
}
