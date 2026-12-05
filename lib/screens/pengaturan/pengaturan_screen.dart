import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../data/repositories/backup_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profil_provider.dart';
import '../pengeluaran/kategori_pengeluaran_screen.dart';
import 'dialog_profil.dart';
import 'ubah_pin_screen.dart';

/// Layar Pengaturan: profil warung, ubah PIN, kategori, backup, tentang.
class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final BackupRepository _backup = BackupRepository();
  bool _sibuk = false;

  Future<String> _folderBackup() async {
    final folder = await getApplicationDocumentsDirectory();
    return p.join(folder.path, 'backup');
  }

  Future<void> _cadangkan() async {
    setState(() => _sibuk = true);
    try {
      final hasil = await _backup.buatBackup(await _folderBackup());
      if (!mounted) return;
      setState(() => _sibuk = false);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Backup berhasil'),
          content: Text(
            '${hasil.jumlahTabel} tabel dicadangkan ke:\n${hasil.path}',
            style: const TextStyle(fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _backup.bagikan(hasil.path);
              },
              child: const Text('Bagikan'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      _pesan('Gagal mencadangkan: $e');
    }
  }

  /// Pulihkan data dari file JSON. [dataJson] diisi saat dipanggil dari test.
  Future<void> _pulihkan(Object? dataJson) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pulihkan Data?'),
        content: const Text(
          'Seluruh data saat ini akan DIGANTI dengan isi backup. '
          'Tindakan ini tidak bisa dibatalkan.',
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
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    setState(() => _sibuk = true);
    try {
      final jumlah = await _backup.pulihkanDariJson(dataJson);
      if (!mounted) return;
      setState(() => _sibuk = false);
      _pesan('$jumlah baris data dipulihkan');
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      _pesan('Gagal memulihkan: $e');
    }
  }

  /// Pilih file backup lewat pemilih file sistem lalu pulihkan.
  Future<void> _pilihDanPulihkan() async {
    // API file_picker 13: metode statis, mengembalikan List<PlatformFile>.
    final hasil = await FilePicker.pickFiles(
      dialogTitle: 'Pilih file backup (.json)',
      type: FileType.any,
    );
    if (hasil.isEmpty) return;
    final path = hasil.first.path;
    if (path == null) return;
    if (!mounted) return;

    setState(() => _sibuk = true);
    try {
      final data = jsonDecode(await File(path).readAsString());
      if (!mounted) return;
      setState(() => _sibuk = false);
      await _pulihkan(data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      _pesan('File backup tidak valid: $e');
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks)),
    );
  }

  void _tentang() {
    showAboutDialog(
      context: context,
      applicationName: AppStrings.namaAplikasi,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.storefront,
        size: 48,
        color: AppColors.primary,
      ),
      children: [
        const Text(
          'Aplikasi kasir offline untuk warung mie ayam: '
          'penjualan, pengeluaran, dan laporan laba rugi.',
        ),
        const SizedBox(height: AppSizes.jarakKecil),
        const Text(
          'Dibuat dengan Flutter, SQLite, dan provider. '
          'Seluruh data disimpan di perangkat.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.jarakSedang),
        children: [
          _kartu(
            judul: 'Profil Warung',
            subtitle: '${profil.nama}'
                '${profil.alamat.isEmpty ? '' : '\n${profil.alamat}'}',
            ikon: Icons.storefront_outlined,
            onTap: () => tampilkanDialogProfil(context),
          ),
          _kartu(
            judul: 'Ubah PIN',
            subtitle: 'Ganti PIN pembuka aplikasi',
            ikon: Icons.password,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UbahPinScreen()),
            ),
          ),
          _kartu(
            judul: 'Kategori Pengeluaran',
            subtitle: 'Tambah, ubah, hapus kategori',
            ikon: Icons.label_outline,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const KategoriPengeluaranScreen(),
              ),
            ),
          ),
          _kartu(
            judul: 'Cadangkan Data',
            subtitle: _sibuk
                ? 'Sedang memproses...'
                : 'Simpan seluruh data ke file JSON',
            ikon: Icons.backup_outlined,
            onTap: _sibuk ? null : _cadangkan,
          ),
          _kartu(
            judul: 'Pulihkan Data',
            subtitle: 'Ganti data dengan isi file backup',
            ikon: Icons.restore,
            onTap: _sibuk ? null : _pilihDanPulihkan,
          ),
          _kartu(
            judul: 'Tentang Aplikasi',
            subtitle: 'Versi 1.0.0',
            ikon: Icons.info_outline,
            onTap: _tentang,
          ),
          const SizedBox(height: AppSizes.jarakBesar),
          Center(
            child: TextButton.icon(
              onPressed: () => context.read<AuthProvider>().keluar(),
              icon: const Icon(Icons.lock_outline),
              label: const Text('Kunci Aplikasi'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu({
    required String judul,
    required String subtitle,
    required IconData ikon,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.jarakKecil),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(ikon, color: AppColors.primary),
          title: Text(
            judul,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: const Icon(Icons.chevron_right, size: 20),
        ),
      ),
    );
  }
}
