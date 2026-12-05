import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/riwayat_provider.dart';
import '../../widgets/kartu_riwayat.dart';
import '../../widgets/keadaan_kosong.dart';
import 'detail_riwayat_screen.dart';

/// Layar Riwayat: pilih tanggal, cari nomor transaksi, daftar transaksi.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final TextEditingController _cariController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<RiwayatProvider>().muat();
    });
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final provider = context.read<RiwayatProvider>();
    final hasil = await showDatePicker(
      context: context,
      initialDate: provider.tanggal,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Pilih tanggal',
    );
    if (hasil != null) await provider.ubahTanggal(hasil);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RiwayatProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.jarakSedang),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pilihTanggal,
                        icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(formatTanggal(provider.tanggal)),
                      ),
                    ),
                    const SizedBox(width: AppSizes.jarakKecil),
                    if (!_tanggalHariIni(provider.tanggal))
                      IconButton(
                        tooltip: 'Kembali ke hari ini',
                        icon: const Icon(Icons.today),
                        onPressed: () =>
                            provider.ubahTanggal(DateTime.now()),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.jarakKecil),
                TextField(
                  controller: _cariController,
                  onChanged: provider.setKataKunci,
                  decoration: InputDecoration(
                    hintText: 'Cari nomor transaksi...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: provider.kataKunci.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _cariController.clear();
                              provider.setKataKunci('');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: AppSizes.jarakKecil),
                _ringkasanHari(provider),
              ],
            ),
          ),
          Expanded(child: _isi(provider)),
        ],
      ),
    );
  }

  bool _tanggalHariIni(DateTime tanggal) {
    final sekarang = DateTime.now();
    return tanggal.year == sekarang.year &&
        tanggal.month == sekarang.month &&
        tanggal.day == sekarang.day;
  }

  Widget _ringkasanHari(RiwayatProvider provider) {
    return Row(
      children: [
        Text(
          '${provider.daftar.length} transaksi',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        const Text(
          'Masuk ',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        Text(
          formatRupiah(provider.totalSelesai),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.pemasukan,
          ),
        ),
      ],
    );
  }

  Widget _isi(RiwayatProvider provider) {
    if (provider.memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.galat != null) {
      return KeadaanKosong(
        ikon: Icons.error_outline,
        pesan: provider.galat!,
        aksiLabel: 'Coba lagi',
        onAksi: provider.muat,
      );
    }
    if (provider.daftar.isEmpty) {
      return KeadaanKosong(
        ikon: Icons.receipt_long_outlined,
        pesan: provider.kataKunci.isEmpty
            ? 'Belum ada transaksi pada tanggal ini'
            : 'Tidak ada transaksi dengan nomor itu',
      );
    }

    return RefreshIndicator(
      onRefresh: provider.muat,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.jarakSedang,
          0,
          AppSizes.jarakSedang,
          AppSizes.jarakBesar,
        ),
        itemCount: provider.daftar.length,
        itemBuilder: (context, index) {
          final item = provider.daftar[index];
          return KartuRiwayat(
            item: item,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailRiwayatScreen(
                    transaksiId: item.transaksi.id!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
