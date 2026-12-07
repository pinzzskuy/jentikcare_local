import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// ==========================================
// DATA AWAL (SEEDING)
// ==========================================
List<Map<String, dynamic>> getInitialSeedData() {
  final wargaAwal = <Map<String, String>>[
    {'namaKK': 'Siti Aminah', 'alamat': 'Jl. Dadapsari No. 12', 'rt': 'RT 01'},
    {'namaKK': 'Budi Santoso', 'alamat': 'Jl. Kakap No. 08', 'rt': 'RT 01'},
    {'namaKK': 'Dewi Lestari', 'alamat': 'Jl. Layur No. 17', 'rt': 'RT 01'},
    {'namaKK': 'Agus Setiawan', 'alamat': 'Jl. Petek No. 21', 'rt': 'RT 01'},
    {
      'namaKK': 'Rina Wulandari',
      'alamat': 'Jl. Purwogondo No. 06',
      'rt': 'RT 01',
    },
    {
      'namaKK': 'Joko Prasetyo',
      'alamat': 'Jl. Bandarharjo No. 14',
      'rt': 'RT 01',
    },
    {'namaKK': 'Nurhayati', 'alamat': 'Gang Dadapsari No. 03', 'rt': 'RT 01'},
    {'namaKK': 'Eko Purnomo', 'alamat': 'Jl. Dadapsari No. 24', 'rt': 'RT 02'},
    {'namaKK': 'Sri Wahyuni', 'alamat': 'Jl. Kakap No. 11', 'rt': 'RT 02'},
    {'namaKK': 'Mulyono', 'alamat': 'Jl. Layur No. 05', 'rt': 'RT 02'},
    {'namaKK': 'Fitri Handayani', 'alamat': 'Jl. Petek No. 32', 'rt': 'RT 02'},
    {
      'namaKK': 'Hendra Kurniawan',
      'alamat': 'Jl. Purwogondo No. 19',
      'rt': 'RT 02',
    },
    {
      'namaKK': 'Yuni Kartika',
      'alamat': 'Jl. Bandarharjo No. 27',
      'rt': 'RT 02',
    },
    {
      'namaKK': 'Wahyu Nugroho',
      'alamat': 'Gang Dadapsari No. 09',
      'rt': 'RT 02',
    },
    {'namaKK': 'Darmiati', 'alamat': 'Jl. Dadapsari No. 31', 'rt': 'RT 03'},
    {'namaKK': 'Rudi Hartono', 'alamat': 'Jl. Kakap No. 16', 'rt': 'RT 03'},
    {'namaKK': 'Lina Marlina', 'alamat': 'Jl. Layur No. 28', 'rt': 'RT 03'},
    {'namaKK': 'Teguh Firmansyah', 'alamat': 'Jl. Petek No. 13', 'rt': 'RT 03'},
    {
      'namaKK': 'Endang Susilowati',
      'alamat': 'Jl. Purwogondo No. 22',
      'rt': 'RT 03',
    },
    {
      'namaKK': 'Fajar Ramadhan',
      'alamat': 'Jl. Bandarharjo No. 35',
      'rt': 'RT 03',
    },
    {'namaKK': 'Mariam', 'alamat': 'Gang Dadapsari No. 12', 'rt': 'RT 03'},
    {'namaKK': 'Dedi Irawan', 'alamat': 'Jl. Dadapsari No. 39', 'rt': 'RT 04'},
    {'namaKK': 'Ningsih Puspita', 'alamat': 'Jl. Kakap No. 23', 'rt': 'RT 04'},
    {'namaKK': 'Bambang Riyadi', 'alamat': 'Jl. Layur No. 34', 'rt': 'RT 04'},
    {'namaKK': 'Putri Anggraini', 'alamat': 'Jl. Petek No. 41', 'rt': 'RT 04'},
    {
      'namaKK': 'Slamet Riyanto',
      'alamat': 'Jl. Purwogondo No. 30',
      'rt': 'RT 04',
    },
    {
      'namaKK': 'Ratna Komalasari',
      'alamat': 'Jl. Bandarharjo No. 43',
      'rt': 'RT 04',
    },
  ];
  final tanggal = DateTime.now().toIso8601String();

  return List.generate(wargaAwal.length, (index) {
    final warga = wargaAwal[index];
    final alamat =
        '${warga['alamat']}, ${warga['rt']}/RW 03, Kel. Dadapsari, Semarang Utara';
    return {
      'id': index + 1,
      'tanggal': tanggal,
      'namaKK': warga['namaKK'],
      'alamat': alamat,
      'rt': warga['rt'],
      'kader': 'Kader Maya',
      'jumlahDiperiksa': 0,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(<String>[]),
      'tindakan': 'Belum Diperiksa',
      'catatan': null,
    };
  });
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
