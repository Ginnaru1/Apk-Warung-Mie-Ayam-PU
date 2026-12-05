import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../providers/pengeluaran_provider.dart';
import '../../widgets/keadaan_kosong.dart';
import '../../widgets/kotak_total_pengeluaran.dart';
import 'form_pengeluaran_screen.dart';
import 'kategori_pengeluaran_screen.dart';

/// Layar Pengeluaran: daftar per tanggal + total hari/bulan,
/// FAB tambah, ketuk untuk ubah, ikon hapus dengan konfirmasi.
class PengeluaranScreen extends StatefulWidget {
  const PengeluaranScreen({super.key});

  @override
  State<PengeluaranScreen> createState() => _PengeluaranScreenState();
}

class _PengeluaranScreenState extends State<PengeluaranScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PengeluaranProvider>().muat();
    });
  }

  Future<void> _bukaForm({int? index}) async {
    final provider = context.read<PengeluaranProvider>();
    final data = index == null ? null : provider.daftar[index];
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FormPengeluaranScreen(
          pengeluaran: data,
          tanggalAwal: provider.tanggal,
        ),
      ),
    );
  }

  Future<void> _pilihTanggal() async {
    final provider = context.read<PengeluaranProvider>();
    final hasil = await showDatePicker(
      context: context,
      initialDate: provider.tanggal,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Pilih tanggal',
    );
    if (hasil != null) await provider.ubahTanggal(hasil);
  }

  Future<void> _konfirmasiHapus(int index) async {
    final provider = context.read<PengeluaranProvider>();
    final data = provider.daftar[index];

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengeluaran?'),
        content: Text(
          'Pengeluaran ${formatRupiah(data.jumlah)} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pengeluaran,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    await provider.hapus(data);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengeluaran dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PengeluaranProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengeluaran'),
        actions: [
          IconButton(
            tooltip: 'Kategori pengeluaran',
            icon: const Icon(Icons.label_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const KategoriPengeluaranScreen(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.jarakSedang),
            child: Column(
              children: [
                OutlinedButton.icon(
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(formatTanggal(provider.tanggal)),
                ),
                const SizedBox(height: AppSizes.jarakKecil),
                Row(
                  children: [
                    Expanded(
                      child: KotakTotalPengeluaran(
                        label: 'Hari ini',
                        nilai: provider.totalHari,
                      ),
                    ),
                    const SizedBox(width: AppSizes.jarakKecil),
                    Expanded(
                      child: KotakTotalPengeluaran(
                        label: formatBulanTahun(provider.tanggal),
                        nilai: provider.totalBulan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _isi(provider)),
        ],
      ),
    );
  }

  Widget _isi(PengeluaranProvider provider) {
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
        ikon: Icons.payments_outlined,
        pesan: 'Belum ada pengeluaran pada tanggal ini',
        aksiLabel: 'Tambah Pengeluaran',
        onAksi: () => _bukaForm(),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.muat,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.jarakSedang,
          0,
          AppSizes.jarakSedang,
          96,
        ),
        itemCount: provider.daftar.length,
        itemBuilder: (context, index) {
          final item = provider.daftar[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.jarakKecil),
            child: Card(
              child: ListTile(
                onTap: () => _bukaForm(index: index),
                title: Text(
                  provider.namaKategori(item.kategoriId),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                subtitle: Text(
                  [
                    if (item.keterangan != null) item.keterangan!,
                    formatTanggal(item.tanggal),
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatRupiah(item.jumlah),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.pengeluaran,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      color: AppColors.pengeluaran,
                      onPressed: () => _konfirmasiHapus(index),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
