/// Model tabel `kategori_menu`.
class KategoriMenu {
  final int? id;
  final String nama;

  const KategoriMenu({this.id, required this.nama});

  factory KategoriMenu.fromMap(Map<String, Object?> map) {
    return KategoriMenu(
      id: map['id'] as int?,
      nama: map['nama'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
    };
  }

  KategoriMenu copyWith({int? id, String? nama}) {
    return KategoriMenu(
      id: id ?? this.id,
      nama: nama ?? this.nama,
    );
  }
}
