import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/laporan.dart';
import '../../widgets/grafik_pemasukan_pengeluaran.dart';
import '../../providers/laporan_provider.dart';
import '../../widgets/kartu_ringkasan.dart';
import '../../data/services/pdf_service.dart';
import '../../providers/profil_provider.dart';
import '../../widgets/keadaan_kosong.dart';
import '../../widgets/tombol_pdf.dart';
import '../../widgets/tabel_laporan.dart';

/// Layar Laporan laba rugi: filter periode, ringkasan, grafik, tabel.
class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LaporanProvider>().pilihHariIni();
    });
  }

  Future<void> _pilihRentang(LaporanProvider provider) async {
    final hasil = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Pilih rentang tanggal',
      saveText: 'Terapkan',
    );
    if (hasil != null) {
      await provider.pilihRentang(hasil.start, hasil.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LaporanProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.jarakSedang),
        children: [
          _pilihanPeriode(provider),
          const SizedBox(height: AppSizes.jarakSedang),
          Text(
            'Periode: ${formatTanggal(provider.dari)}'
            '${_labelAkhir(provider)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.jarakSedang),
          if (provider.memuat)
            const Padding(
              padding: EdgeInsets.all(AppSizes.jarakBesar),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.galat != null)
            KeadaanKosong(
              ikon: Icons.error_outline,
              pesan: provider.galat!,
              aksiLabel: 'Coba lagi',
              onAksi: provider.muat,
            )
          else
            ..._isi(provider),
        ],
      ),
    );
  }

  String _labelAkhir(LaporanProvider provider) {
    if (provider.periode == PeriodeLaporan.hariIni) return '';
    if (provider.periode == PeriodeLaporan.bulanIni) return '';
    return ' s/d ${formatTanggal(provider.sampai)}';
  }

  Widget _pilihanPeriode(LaporanProvider provider) {
    return Wrap(
      spacing: AppSizes.jarakKecil,
      runSpacing: AppSizes.jarakKecil,
      children: [
        ChoiceChip(
          label: const Text('Hari ini'),
          selected: provider.periode == PeriodeLaporan.hariIni,
          onSelected: (_) => provider.pilihHariIni(),
        ),
        ChoiceChip(
          label: const Text('Bulan ini'),
          selected: provider.periode == PeriodeLaporan.bulanIni,
          onSelected: (_) => provider.pilihBulanIni(),
        ),
        ChoiceChip(
          label: const Text('Rentang tanggal'),
          selected: provider.periode == PeriodeLaporan.rentang,
          onSelected: (_) => _pilihRentang(provider),
        ),
      ],
    );
  }

  List<Widget> _isi(LaporanProvider provider) {
    final ringkasan = provider.ringkasan;
    final labaPositif = ringkasan.laba >= 0;

    return [
      Row(
        children: [
          Expanded(
            child: KartuRingkasan(
              label: 'Pemasukan',
              nilai: ringkasan.pemasukan,
              warna: AppColors.pemasukan,
              ikon: Icons.south_west,
            ),
          ),
          const SizedBox(width: AppSizes.jarakKecil),
          Expanded(
            child: KartuRingkasan(
              label: 'Pengeluaran',
              nilai: ringkasan.pengeluaran,
              warna: AppColors.pengeluaran,
              ikon: Icons.north_east,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSizes.jarakKecil),
      KartuRingkasan(
        label: labaPositif ? 'Laba' : 'Rugi',
        nilai: ringkasan.laba.abs(),
        warna: labaPositif ? AppColors.pemasukan : AppColors.pengeluaran,
        ikon: labaPositif ? Icons.trending_up : Icons.trending_down,
        sorot: true,
      ),
      const SizedBox(height: AppSizes.jarakKecil),
      Row(
        children: [
          Expanded(
            child: _kartuKecil(
              'Transaksi',
              '${ringkasan.jumlahTransaksi}',
            ),
          ),
          const SizedBox(width: AppSizes.jarakKecil),
          Expanded(
            child: _kartuKecil(
              'Rata-rata',
              formatRupiah(ringkasan.rataRataPerTransaksi),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSizes.jarakBesar),
      GrafikPemasukanPengeluaran(data: provider.grafik),
      const SizedBox(height: AppSizes.jarakBesar),
      _tabelMenuTerlaris(ringkasan),
      const SizedBox(height: AppSizes.jarakBesar),
      _tabelPengeluaran(ringkasan),
      const SizedBox(height: AppSizes.jarakBesar),
      TombolPdf(
        namaFile: 'laporan_'
            '${provider.dari.year}${provider.dari.month.toString().padLeft(2, '0')}'
            '${provider.dari.day.toString().padLeft(2, '0')}.pdf',
        buatDokumen: () {
          final profil = context.read<ProfilProvider>();
          return PdfService().buatLaporan(
            ringkasan: ringkasan,
            dari: provider.dari,
            sampai: provider.sampai,
            namaWarung: profil.nama,
          );
        },
      ),
      const SizedBox(height: AppSizes.jarakBesar),
    ];
  }

  Widget _kartuKecil(String label, String nilai) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.jarakSedang),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              nilai,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabelMenuTerlaris(RingkasanLaporan ringkasan) {
    return TabelLaporan(
      judul: 'Penjualan per Menu',
      kosong: ringkasan.menuTerlaris.isEmpty,
      pesanKosong: 'Belum ada penjualan pada periode ini',
      kolom: const ['Menu', 'Porsi', 'Total'],
      baris: [
        for (final item in ringkasan.menuTerlaris)
          [
            item.namaMenu,
            '${item.porsi}',
            formatRupiah(item.total),
          ],
      ],
    );
  }

  Widget _tabelPengeluaran(RingkasanLaporan ringkasan) {
    return TabelLaporan(
      judul: 'Pengeluaran per Kategori',
      kosong: ringkasan.pengeluaranPerKategori.isEmpty,
      pesanKosong: 'Belum ada pengeluaran pada periode ini',
      kolom: const ['Kategori', '', 'Total'],
      baris: [
        for (final item in ringkasan.pengeluaranPerKategori)
          [
            item.namaKategori,
            '',
            formatRupiah(item.total),
          ],
      ],
    );
  }
}
