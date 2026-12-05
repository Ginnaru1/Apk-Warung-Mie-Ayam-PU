/// Model tabel `kategori_pengeluaran`.
class KategoriPengeluaran {
  final int? id;
  final String nama;

  const KategoriPengeluaran({this.id, required this.nama});

  factory KategoriPengeluaran.fromMap(Map<String, Object?> map) {
    return KategoriPengeluaran(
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
}
