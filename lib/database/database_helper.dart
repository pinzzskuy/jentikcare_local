import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// ==========================================
// DATA AWAL (SEEDING)
// ==========================================
List<Map<String, dynamic>> getInitialSeedData() {
  return [
    {
      'id': 1,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'namaKK': 'Pak Tommy Aryatama',
      'alamat':
          'Jl. Darat Lasimin 1 No. 12, RT 02/RW 03, Kel. Dadapsari, Semarang',
      'rt': 'RT 02',
      'kader': 'Kader Maya',
      'jumlahDiperiksa': 3,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Bak Mandi', 'Tandon Air']),
      'tindakan': 'Edukasi 3M Plus',
      'catatan': 'Bak mandi bersih & tertutup rapat',
    },
    {
      'id': 2,
      'tanggal': DateTime(2026, 10, 18).toIso8601String(),
      'namaKK': 'Pak Eko Risqullah',
      'alamat': 'Jl. Cucut No. 04, RT 01/RW 03, Kel. Dadapsari, Semarang',
      'rt': 'RT 01',
      'kader': 'Kader Rian',
      'jumlahDiperiksa': 4,
      'jumlahPositif': 1,
      'jenisPenampungan': jsonEncode(['Drum Air', 'Bak Mandi']),
      'tindakan': 'Pengurasan & Penaburan Abate',
      'catatan': 'Ditemukan jentik aktif pada drum penampungan luar',
    },
    {
      'id': 3,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'namaKK': 'Pak Slamet Cahyono',
      'alamat':
          'Jl. Tambra Dalam IV No. 18, RT 04/RW 02, Kel. Dadapsari, Semarang',
      'rt': 'RT 04',
      'kader': 'Kader Sinta',
      'jumlahDiperiksa': 2,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Tandon Air']),
      'tindakan': 'Penaburan Abate',
      'catatan': 'Tandon air bersih dan ditaburi abate',
    },
    {
      'id': 4,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'namaKK': 'Pak Wowok Raissha',
      'alamat': 'Jl. Kerapu Raya No. 25, RT 03/RW 01, Kel. Dadapsari, Semarang',
      'rt': 'RT 03',
      'kader': 'Kader Dwi',
      'jumlahDiperiksa': 5,
      'jumlahPositif': 2,
      'jenisPenampungan': jsonEncode(['Ban Bekas', 'Pot Bunga']),
      'tindakan': 'Pemberantasan Sarang Nyamuk (PSN)',
      'catatan': 'Jentik aktif bersarang di genangan ban bekas halaman',
    },
    {
      'id': 5,
      'tanggal': DateTime(2026, 10, 19).toIso8601String(),
      'namaKK': 'Pak Budi Zahra',
      'alamat': 'Jl. Kakap No. 08, RT 02/RW 01, Kel. Dadapsari, Semarang',
      'rt': 'RT 02',
      'kader': 'Kader Anisa',
      'jumlahDiperiksa': 2,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Bak Mandi']),
      'tindakan': 'Pemantauan Rutin',
      'catatan': 'Kondisi lingkungan kering dan terawat baik',
    },
    {
      'id': 6,
      'tanggal': DateTime(2026, 10, 19).toIso8601String(),
      'namaKK': 'Pak Johan Efendi',
      'alamat':
          'Jl. Darat Tempel No. 15, RT 05/RW 03, Kel. Dadapsari, Semarang',
      'rt': 'RT 05',
      'kader': 'Kader Rian',
      'jumlahDiperiksa': 3,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Bak Mandi', 'Dispenser']),
      'tindakan': 'Edukasi 3M Plus',
      'catatan': 'Air bersih rutin dikuras setiap pekan',
    },
  ];
}

// ==========================================
// 2. DATABASE HELPER (SINGLETON SQLITE)
// ==========================================
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final folder = await getDatabasesPath();
    final path = p.join(folder, 'jentikcare.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pemeriksaan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT NOT NULL,
            namaKK TEXT NOT NULL,
            alamat TEXT NOT NULL,
            rt TEXT NOT NULL,
            kader TEXT NOT NULL,
            jumlahDiperiksa INTEGER NOT NULL,
            jumlahPositif INTEGER NOT NULL,
            jenisPenampungan TEXT NOT NULL,
            tindakan TEXT NOT NULL,
            catatan TEXT
          )
        ''');

        for (final item in getInitialSeedData()) {
          final mapCopy = Map<String, dynamic>.from(item)..remove('id');
          await db.insert('pemeriksaan', mapCopy);
        }
      },
    );
  }
}
