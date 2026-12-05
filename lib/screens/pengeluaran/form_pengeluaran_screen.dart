import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/pengeluaran.dart';
import '../../providers/pengeluaran_provider.dart';
import '../../widgets/input_rupiah.dart';

/// Form tambah atau ubah pengeluaran.
/// Jika [pengeluaran] null berarti mode tambah.
class FormPengeluaranScreen extends StatefulWidget {
  final Pengeluaran? pengeluaran;
  final DateTime tanggalAwal;

  const FormPengeluaranScreen({
    super.key,
    this.pengeluaran,
    required this.tanggalAwal,
  });

  @override
  State<FormPengeluaranScreen> createState() => _FormPengeluaranScreenState();
}

class _FormPengeluaranScreenState extends State<FormPengeluaranScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _keteranganController;
  late final TextEditingController _jumlahController;

  late DateTime _tanggal;
  int? _kategoriId;
  bool _menyimpan = false;

  bool get _modeUbah => widget.pengeluaran != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.pengeluaran;
    _keteranganController =
        TextEditingController(text: awal?.keterangan ?? '');
    _jumlahController = TextEditingController(
      text: awal == null ? '' : formatAngka(awal.jumlah),
    );
    _tanggal = awal?.tanggal ?? widget.tanggalAwal;
    _kategoriId = awal?.kategoriId;
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: 'Tanggal pengeluaran',
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PengeluaranProvider>();
    setState(() => _menyimpan = true);

    final keterangan = _keteranganController.text.trim();
    final data = Pengeluaran(
      id: widget.pengeluaran?.id,
      tanggal: _tanggal,
      kategoriId: _kategoriId,
      keterangan: keterangan.isEmpty ? null : keterangan,
      jumlah: InputRupiah.bacaNilai(_jumlahController.text),
    );

    try {
      if (_modeUbah) {
        await provider.ubah(data);
      } else {
        await provider.tambah(data);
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
    final kategori = context.watch<PengeluaranProvider>().kategori;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Pengeluaran' : 'Tambah Pengeluaran'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.jarakBesar),
          children: [
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal'),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18),
                    const SizedBox(width: AppSizes.jarakKecil),
                    Text(formatTanggal(_tanggal)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            DropdownButtonFormField<int>(
              initialValue: _kategoriId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              hint: const Text('Pilih kategori'),
              items: [
                for (final item in kategori)
                  DropdownMenuItem<int>(
                    value: item.id,
                    child: Text(item.nama),
                  ),
              ],
              onChanged: (nilai) => setState(() => _kategoriId = nilai),
              validator: (nilai) =>
                  nilai == null ? 'Kategori wajib dipilih' : null,
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            TextFormField(
              controller: _keteranganController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
                hintText: 'Contoh: beli mie 5 kg',
              ),
            ),
            const SizedBox(height: AppSizes.jarakBesar),
            InputRupiah(
              controller: _jumlahController,
              label: 'Nominal',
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
