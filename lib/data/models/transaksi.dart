/// Model tabel `transaksi`.
/// Semua nominal berupa integer rupiah.
class Transaksi {
  final int? id;
  final String nomor;
  final DateTime waktu;
  final String jenisPesanan; // 'makan_di_tempat' | 'bungkus'
  final int subtotal;
  final int diskon;
  final int total;
  final int bayar;
  final int kembalian;
  final String metodeBayar; // 'tunai' | 'qris' | 'transfer'
  final String status; // 'selesai' | 'batal'
  final String? alasanBatal;

  const Transaksi({
    this.id,
    required this.nomor,
    required this.waktu,
    required this.jenisPesanan,
    required this.subtotal,
    this.diskon = 0,
    required this.total,
    required this.bayar,
    required this.kembalian,
    required this.metodeBayar,
    this.status = 'selesai',
    this.alasanBatal,
  });

  bool get dibatalkan => status == 'batal';

  factory Transaksi.fromMap(Map<String, Object?> map) {
    return Transaksi(
      id: map['id'] as int?,
      nomor: map['nomor'] as String,
      waktu: DateTime.parse(map['waktu'] as String),
      jenisPesanan: map['jenis_pesanan'] as String,
      subtotal: map['subtotal'] as int,
      diskon: map['diskon'] as int? ?? 0,
      total: map['total'] as int,
      bayar: map['bayar'] as int,
      kembalian: map['kembalian'] as int,
      metodeBayar: map['metode_bayar'] as String,
      status: map['status'] as String? ?? 'selesai',
      alasanBatal: map['alasan_batal'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'nomor': nomor,
      'waktu': waktu.toIso8601String(),
      'jenis_pesanan': jenisPesanan,
      'subtotal': subtotal,
      'diskon': diskon,
      'total': total,
      'bayar': bayar,
      'kembalian': kembalian,
      'metode_bayar': metodeBayar,
      'status': status,
      'alasan_batal': alasanBatal,
    };
  }

  Transaksi copyWith({
    int? id,
    String? nomor,
    DateTime? waktu,
    String? jenisPesanan,
    int? subtotal,
    int? diskon,
    int? total,
    int? bayar,
    int? kembalian,
    String? metodeBayar,
    String? status,
    String? alasanBatal,
  }) {
    return Transaksi(
      id: id ?? this.id,
      nomor: nomor ?? this.nomor,
      waktu: waktu ?? this.waktu,
      jenisPesanan: jenisPesanan ?? this.jenisPesanan,
      subtotal: subtotal ?? this.subtotal,
      diskon: diskon ?? this.diskon,
      total: total ?? this.total,
      bayar: bayar ?? this.bayar,
      kembalian: kembalian ?? this.kembalian,
      metodeBayar: metodeBayar ?? this.metodeBayar,
      status: status ?? this.status,
      alasanBatal: alasanBatal ?? this.alasanBatal,
    );
  }
}
