import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../data/models/laporan.dart';

/// Grafik batang pemasukan (hijau) vs pengeluaran (merah).
class GrafikPemasukanPengeluaran extends StatelessWidget {
  final List<TitikHarian> data;
  final double tinggi;

  const GrafikPemasukanPengeluaran({
    super.key,
    required this.data,
    this.tinggi = 200,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: tinggi,
        child: const Center(
          child: Text(
            'Belum ada data untuk digrafikkan',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    // Skala sumbu Y: nilai terbesar dibulatkan ke atas agar batang tidak mentok.
    final nilaiMaks = data.fold<int>(0, (maks, item) {
      final terbesar =
          item.pemasukan > item.pengeluaran ? item.pemasukan : item.pengeluaran;
      return terbesar > maks ? terbesar : maks;
    });
    final batasAtas = nilaiMaks == 0 ? 1000.0 : nilaiMaks * 1.2;

    return Column(
      children: [
        SizedBox(
          height: tinggi,
          child: BarChart(
            BarChartData(
              maxY: batasAtas,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final item = data[group.x];
                    final label =
                        rodIndex == 0 ? 'Masuk' : 'Keluar';
                    return BarTooltipItem(
                      '${formatTanggal(item.tanggal)}\n'
                      '$label ${formatRupiah(rod.toY.round())}',
                      const TextStyle(color: Colors.white, fontSize: 11),
                    );
                  },
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (nilai) => FlLine(
                  color: AppColors.textSecondary.withValues(alpha: 0.15),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (nilai, meta) {
                      if (nilai == 0) return const SizedBox.shrink();
                      return Text(
                        _ringkasAngka(nilai.toInt()),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (nilai, meta) {
                      final index = nilai.toInt();
                      if (index < 0 || index >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          formatTanggalSingkat(data[index].tanggal),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 2,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].pemasukan.toDouble(),
                        color: AppColors.pemasukan,
                        width: _lebarBatang(),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      BarChartRodData(
                        toY: data[i].pengeluaran.toDouble(),
                        color: AppColors.pengeluaran,
                        width: _lebarBatang(),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.jarakKecil),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legenda(AppColors.pemasukan, 'Pemasukan'),
            const SizedBox(width: AppSizes.jarakBesar),
            _legenda(AppColors.pengeluaran, 'Pengeluaran'),
          ],
        ),
      ],
    );
  }

  double _lebarBatang() {
    // Lebih tipis saat titik data banyak agar tidak bertumpuk.
    if (data.length > 20) return 3;
    if (data.length > 10) return 6;
    return 10;
  }

  Widget _legenda(Color warna, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Ringkas sumbu Y: 12500 -> "12,5rb".
  String _ringkasAngka(int nilai) {
    if (nilai >= 1000000) {
      return '${(nilai / 1000000).toStringAsFixed(1)}jt';
    }
    if (nilai >= 1000) {
      return '${(nilai / 1000).toStringAsFixed(nilai % 1000 == 0 ? 0 : 1)}rb';
    }
    return '$nilai';
  }
}
