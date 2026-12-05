/// Model tabel `detail_transaksi`.
/// Nama dan harga disalin dari menu saat transaksi terjadi,
/// sehingga perubahan harga menu tidak mengubah riwayat.
class DetailTransaksi {
  final int? id;
  final int transaksiId;
  final int? menuId;
  final String namaMenu;
  final int hargaSatuan;
  final int jumlah;
  final int subtotal;
  final String? catatan;

  const DetailTransaksi({
    this.id,
    required this.transaksiId,
    this.menuId,
    required this.namaMenu,
    required this.hargaSatuan,
    required this.jumlah,
    required this.subtotal,
    this.catatan,
  });

  factory DetailTransaksi.fromMap(Map<String, Object?> map) {
    return DetailTransaksi(
      id: map['id'] as int?,
      transaksiId: map['transaksi_id'] as int,
      menuId: map['menu_id'] as int?,
      namaMenu: map['nama_menu'] as String,
      hargaSatuan: map['harga_satuan'] as int,
      jumlah: map['jumlah'] as int,
      subtotal: map['subtotal'] as int,
      catatan: map['catatan'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'transaksi_id': transaksiId,
      'menu_id': menuId,
      'nama_menu': namaMenu,
      'harga_satuan': hargaSatuan,
      'jumlah': jumlah,
      'subtotal': subtotal,
      'catatan': catatan,
    };
  }

  DetailTransaksi copyWith({
    int? id,
    int? transaksiId,
    int? menuId,
    String? namaMenu,
    int? hargaSatuan,
    int? jumlah,
    int? subtotal,
    String? catatan,
  }) {
    return DetailTransaksi(
      id: id ?? this.id,
      transaksiId: transaksiId ?? this.transaksiId,
      menuId: menuId ?? this.menuId,
      namaMenu: namaMenu ?? this.namaMenu,
      hargaSatuan: hargaSatuan ?? this.hargaSatuan,
      jumlah: jumlah ?? this.jumlah,
      subtotal: subtotal ?? this.subtotal,
      catatan: catatan ?? this.catatan,
    );
  }
}
