/// Model tabel `pengeluaran`.
/// Jumlah berupa integer rupiah.
class Pengeluaran {
  final int? id;
  final DateTime tanggal;
  final int? kategoriId;
  final String? keterangan;
  final int jumlah;

  const Pengeluaran({
    this.id,
    required this.tanggal,
    this.kategoriId,
    this.keterangan,
    required this.jumlah,
  });

  factory Pengeluaran.fromMap(Map<String, Object?> map) {
    return Pengeluaran(
      id: map['id'] as int?,
      tanggal: DateTime.parse(map['tanggal'] as String),
      kategoriId: map['kategori_id'] as int?,
      keterangan: map['keterangan'] as String?,
      jumlah: map['jumlah'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'tanggal': tanggal.toIso8601String(),
      'kategori_id': kategoriId,
      'keterangan': keterangan,
      'jumlah': jumlah,
    };
  }
}
