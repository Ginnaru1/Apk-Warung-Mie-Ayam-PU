import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../providers/kasir_provider.dart';

/// Satu baris item pesanan: nama, jumlah x harga, subtotal,
/// tombol kurang/tambah, catatan, dan hapus.
class BarisItemPesanan extends StatelessWidget {
  final ItemPesanan item;
  final int index;
  final VoidCallback onKurangi;
  final VoidCallback onTambah;
  final VoidCallback onHapus;
  final VoidCallback onCatatan;

  const BarisItemPesanan({
    super.key,
    required this.item,
    required this.index,
    required this.onKurangi,
    required this.onTambah,
    required this.onHapus,
    required this.onCatatan,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.jarakKecil),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.menu.nama,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.jumlah} x ${formatRupiah(item.menu.harga)}',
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
              ),
              Text(
                formatRupiah(item.subtotal),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Catatan item',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_note, size: 20),
                color: AppColors.textSecondary,
                onPressed: onCatatan,
              ),
              _tombolKecil(
                ikon: Icons.remove,
                tooltip: 'Kurangi',
                onTap: onKurangi,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.jumlah}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _tombolKecil(
                ikon: Icons.add,
                tooltip: 'Tambah',
                onTap: onTambah,
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Hapus item',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, size: 20),
                color: AppColors.pengeluaran,
                onPressed: onHapus,
              ),
            ],
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _tombolKecil({
    required IconData ikon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(32, 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Icon(ikon, size: 16),
      ),
    );
  }
}
