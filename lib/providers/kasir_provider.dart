import 'package:material_ui/material_ui.dart';

import '../data/models/detail_transaksi.dart';
import '../data/models/menu.dart';
import '../data/models/transaksi.dart';
import '../data/repositories/transaksi_repository.dart';

/// Satu baris pesanan di keranjang kasir.
class ItemPesanan {
  final Menu menu;
  int jumlah;
  String? catatan;

  ItemPesanan({required this.menu, this.jumlah = 1, this.catatan});

  int get subtotal => menu.harga * jumlah;
}

/// Jenis diskon yang dipilih kasir.
enum JenisDiskon { nominal, persen }

/// State keranjang dan proses simpan transaksi.
class KasirProvider extends ChangeNotifier {
  KasirProvider({TransaksiRepository? repo})
      : _repo = repo ?? TransaksiRepository();

  final TransaksiRepository _repo;

  final List<ItemPesanan> _item = [];
  String _jenisPesanan = 'makan_di_tempat';
  int _diskon = 0;
  JenisDiskon _jenisDiskon = JenisDiskon.nominal;
  bool _menyimpan = false;

  List<ItemPesanan> get item => List.unmodifiable(_item);
  String get jenisPesanan => _jenisPesanan;
  JenisDiskon get jenisDiskon => _jenisDiskon;
  bool get menyimpan => _menyimpan;
  bool get kosong => _item.isEmpty;

  /// Jumlah porsi seluruh item.
  int get totalPorsi => _item.fold(0, (total, item) => total + item.jumlah);

  /// Subtotal sebelum diskon.
  int get subtotal => _item.fold(0, (total, item) => total + item.subtotal);

  /// Nilai diskon dalam rupiah, dibatasi tidak melebihi subtotal.
  int get nilaiDiskon {
    if (_diskon <= 0) return 0;
    final nilai = _jenisDiskon == JenisDiskon.nominal
        ? _diskon
        : (subtotal * _diskon) ~/ 100;
    return nilai > subtotal ? subtotal : nilai;
  }

  /// Total yang harus dibayar: subtotal - diskon.
  int get total => subtotal - nilaiDiskon;

  void setJenisPesanan(String jenis) {
    _jenisPesanan = jenis;
    notifyListeners();
  }

  void setDiskon(int nilai, JenisDiskon jenis) {
    _diskon = nilai < 0 ? 0 : nilai;
    _jenisDiskon = jenis;
    notifyListeners();
  }

  /// Tambah satu porsi menu. Jika sudah ada, jumlahnya bertambah.
  void tambahMenu(Menu menu) {
    final index = _item.indexWhere((item) => item.menu.id == menu.id);
    if (index >= 0) {
      _item[index].jumlah++;
    } else {
      _item.add(ItemPesanan(menu: menu));
    }
    notifyListeners();
  }

  void kurangiJumlah(int index) {
    if (index < 0 || index >= _item.length) return;
    if (_item[index].jumlah > 1) {
      _item[index].jumlah--;
    } else {
      _item.removeAt(index);
    }
    notifyListeners();
  }

  void tambahJumlah(int index) {
    if (index < 0 || index >= _item.length) return;
    _item[index].jumlah++;
    notifyListeners();
  }

  void hapusItem(int index) {
    if (index < 0 || index >= _item.length) return;
    _item.removeAt(index);
    notifyListeners();
  }

  void setCatatan(int index, String? catatan) {
    if (index < 0 || index >= _item.length) return;
    final bersih = catatan?.trim();
    _item[index].catatan = (bersih == null || bersih.isEmpty) ? null : bersih;
    notifyListeners();
  }

  /// Jumlah porsi menu tertentu di keranjang (untuk badge di grid).
  int jumlahDiKeranjang(int? menuId) {
    final index = _item.indexWhere((item) => item.menu.id == menuId);
    return index >= 0 ? _item[index].jumlah : 0;
  }

  /// Kosongkan keranjang dan diskon.
  void kosongkan() {
    _item.clear();
    _diskon = 0;
    _jenisDiskon = JenisDiskon.nominal;
    notifyListeners();
  }

  /// Nomor transaksi berikutnya untuk ditampilkan di panel pesanan.
  Future<String> nomorBerikutnya() => _repo.nomorBerikutnya(DateTime.now());

  /// Detail item sebuah transaksi (dipakai layar nota).
  Future<List<DetailTransaksi>> detailTransaksi(int transaksiId) {
    return _repo.detail(transaksiId);
  }

  /// Simpan transaksi. Mengembalikan transaksi yang tersimpan.
  Future<Transaksi> simpanTransaksi({
    required int bayar,
    required String metodeBayar,
  }) async {
    _menyimpan = true;
    notifyListeners();

    try {
      final sekarang = DateTime.now();
      final totalAkhir = total;

      // Metode non-tunai: uang diterima otomatis sama dengan total.
      final bayarAkhir =
          metodeBayar == 'tunai' ? bayar : totalAkhir;

      final transaksi = Transaksi(
        nomor: '', // diisi repository di dalam transaksi database
        waktu: sekarang,
        jenisPesanan: _jenisPesanan,
        subtotal: subtotal,
        diskon: nilaiDiskon,
        total: totalAkhir,
        bayar: bayarAkhir,
        kembalian: bayarAkhir - totalAkhir,
        metodeBayar: metodeBayar,
      );

      final detail = [
        for (final item in _item)
          DetailTransaksi(
            transaksiId: 0, // diisi repository
            menuId: item.menu.id,
            namaMenu: item.menu.nama,
            hargaSatuan: item.menu.harga,
            jumlah: item.jumlah,
            subtotal: item.subtotal,
            catatan: item.catatan,
          ),
      ];

      final hasil = await _repo.simpan(transaksi, detail);
      final tersimpan = transaksi.copyWith(
        id: hasil.id,
        nomor: hasil.nomor,
      );

      kosongkan();
      return tersimpan;
    } finally {
      _menyimpan = false;
      notifyListeners();
    }
  }
}
