/// Model tabel `menu`.
/// Harga disimpan sebagai integer rupiah.
class Menu {
  final int? id;
  final String nama;
  final int harga;
  final int? kategoriId;
  final bool aktif;

  const Menu({
    this.id,
    required this.nama,
    required this.harga,
    this.kategoriId,
    this.aktif = true,
  });

  factory Menu.fromMap(Map<String, Object?> map) {
    return Menu(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      harga: map['harga'] as int,
      kategoriId: map['kategori_id'] as int?,
      aktif: (map['aktif'] as int? ?? 1) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'harga': harga,
      'kategori_id': kategoriId,
      'aktif': aktif ? 1 : 0,
    };
  }

  Menu copyWith({
    int? id,
    String? nama,
    int? harga,
    int? kategoriId,
    bool? aktif,
  }) {
    return Menu(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      kategoriId: kategoriId ?? this.kategoriId,
      aktif: aktif ?? this.aktif,
    );
  }
}
