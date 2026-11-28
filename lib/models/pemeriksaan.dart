import 'dart:convert';

class Pemeriksaan {
  final int? id;
  final DateTime tanggal;
  final String namaKK;
  final String alamat;
  final String rt;
  final String kader;
  final int jumlahDiperiksa;
  final int jumlahPositif;
  final List<String> jenisPenampungan;
  final String tindakan;
  final String? catatan;

  const Pemeriksaan({
    this.id,
    required this.tanggal,
    required this.namaKK,
    required this.alamat,
    required this.rt,
    required this.kader,
    required this.jumlahDiperiksa,
    required this.jumlahPositif,
    required this.jenisPenampungan,
    required this.tindakan,
    this.catatan,
  });

  bool get positif => jumlahPositif > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'namaKK': namaKK,
      'alamat': alamat,
      'rt': rt,
      'kader': kader,
      'jumlahDiperiksa': jumlahDiperiksa,
      'jumlahPositif': jumlahPositif,
      'jenisPenampungan': jsonEncode(jenisPenampungan),
      'tindakan': tindakan,
      'catatan': catatan,
    };
  }

  factory Pemeriksaan.fromMap(Map<String, dynamic> map) {
    final rawJenis = map['jenisPenampungan'];
    List<String> decodedJenis = [];
    if (rawJenis is String) {
      decodedJenis = (jsonDecode(rawJenis) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    } else if (rawJenis is List) {
      decodedJenis = rawJenis.map((e) => e.toString()).toList();
    }

    return Pemeriksaan(
      id: map['id'] as int?,
      tanggal: DateTime.parse(map['tanggal'] as String),
      namaKK: map['namaKK'] as String,
      alamat: map['alamat'] as String,
      rt: map['rt'] as String,
      kader: map['kader'] as String? ?? 'Kader',
      jumlahDiperiksa: (map['jumlahDiperiksa'] as num).toInt(),
      jumlahPositif: (map['jumlahPositif'] as num).toInt(),
      jenisPenampungan: decodedJenis,
      tindakan: map['tindakan'] as String? ?? '-',
      catatan: map['catatan'] as String?,
    );
  }
}
