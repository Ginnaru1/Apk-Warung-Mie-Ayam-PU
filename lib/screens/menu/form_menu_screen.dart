import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/menu.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/input_rupiah.dart';

/// Form tambah atau ubah menu.
/// Jika [menu] null berarti mode tambah.
class FormMenuScreen extends StatefulWidget {
  final Menu? menu;

  const FormMenuScreen({super.key, this.menu});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _hargaController;

  int? _kategoriId;
  bool _aktif = true;
  bool _menyimpan = false;

  bool get _modeUbah => widget.menu != null;

  @override
  void initState() {
    super.initState();
    final menu = widget.menu;
    _namaController = TextEditingController(text: menu?.nama ?? '');
    _hargaController = TextEditingController(
      text: menu == null ? '' : formatAngka(menu.harga),
    );
    _kategoriId = menu?.kategoriId;
    _aktif = menu?.aktif ?? true;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _menyimpan = true);
    final provider = context.read<MenuProvider>();

    final menu = Menu(
      id: widget.menu?.id,
      nama: _namaController.text.trim(),
      harga: InputRupiah.bacaNilai(_hargaController.text),
      kategoriId: _kategoriId,
      aktif: _aktif,
    );

    try {
      if (_modeUbah) {
        await provider.ubahMenu(menu);
      } else {
        await provider.tambahMenu(menu);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.tersimpan)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final kategori = context.watch<MenuProvider>().daftarKategori;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Menu' : 'Tambah Menu'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.jarakBesar),
          children: [
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama menu'),
              validator: (teks) {
                if (teks == null || teks.trim().isEmpty) {
                  return 'Nama menu wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            InputRupiah(
              controller: _hargaController,
              label: 'Harga',
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            DropdownButtonFormField<int?>(
              initialValue: _kategoriId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              hint: const Text('Pilih kategori'),
              items: [
                for (final kategori in kategori)
                  DropdownMenuItem<int?>(
                    value: kategori.id,
                    child: Text(kategori.nama),
                  ),
              ],
              onChanged: (nilai) => setState(() => _kategoriId = nilai),
              validator: (nilai) =>
                  nilai == null ? 'Kategori wajib dipilih' : null,
            ),
            const SizedBox(height: AppSizes.jarakKecil),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Menu aktif'),
              subtitle: const Text(
                'Menu nonaktif tidak muncul di layar kasir',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              value: _aktif,
              onChanged: (nilai) => setState(() => _aktif = nilai),
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            ElevatedButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_modeUbah ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
