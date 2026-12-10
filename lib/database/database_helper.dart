import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/warga_master.dart';

// ==========================================
// DATA AWAL (SEEDING)
// ==========================================
List<Map<String, dynamic>> getInitialSeedData() {
  return [
    {
      'id': 1,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'nama': 'Pak Tommy Aryatama',
      'rt': 'RT 02',
      'kepalaKeluarga': 'Tommy Aryatama',
      'anggotaKeluarga': 'Tommy Aryatama, Rina Aryatama, Dika Aryatama',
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
      'nama': 'Pak Eko Risqullah',
      'rt': 'RT 01',
      'kepalaKeluarga': 'Eko Risqullah',
      'anggotaKeluarga': 'Eko Risqullah, Siti Nurhaliza, Faris Risqullah',
      'kader': 'Kader Rian',
      'jumlahDiperiksa': 4,
      'jumlahPositif': 1,
      'jenisPenampungan': jsonEncode(['Drum Air', 'Bak Mandi']),
      'tindakan': 'Pengurasan & Pembersihan Wadah',
      'catatan': 'Ditemukan jentik aktif pada drum penampungan luar',
    },
    {
      'id': 3,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'nama': 'Pak Slamet Cahyono',
      'rt': 'RT 04',
      'kepalaKeluarga': 'Slamet Cahyono',
      'anggotaKeluarga': 'Slamet Cahyono, Sumiyati',
      'kader': 'Kader Sinta',
      'jumlahDiperiksa': 2,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Tandon Air']),
      'tindakan': 'Pemberian Abate (Abatisasi)',
      'catatan': 'Tandon air bersih dan ditaburi abate',
    },
    {
      'id': 4,
      'tanggal': DateTime(2026, 10, 20).toIso8601String(),
      'nama': 'Pak Wowok Raissha',
      'rt': 'RT 03',
      'kepalaKeluarga': 'Wowok Raissha',
      'anggotaKeluarga': 'Wowok Raissha, Dewi Raissha, Nabila Raissha',
      'kader': 'Kader Dwi',
      'jumlahDiperiksa': 5,
      'jumlahPositif': 2,
      'jenisPenampungan': jsonEncode(['Ban Bekas', 'Pot Bunga']),
      'tindakan': 'Pengurasan & Pembersihan Wadah',
      'catatan': 'Jentik aktif bersarang di genangan ban bekas halaman',
    },
    {
      'id': 5,
      'tanggal': DateTime(2026, 10, 19).toIso8601String(),
      'nama': 'Pak Budi Zahra',
      'rt': 'RT 02',
      'kepalaKeluarga': 'Budi Zahra',
      'anggotaKeluarga': 'Budi Zahra, Zahra Amelia',
      'kader': 'Kader Anisa',
      'jumlahDiperiksa': 2,
      'jumlahPositif': 0,
      'jenisPenampungan': jsonEncode(['Bak Mandi']),
      'tindakan': 'Edukasi 3M Plus',
      'catatan': 'Kondisi lingkungan kering dan terawat baik',
    },
    {
      'id': 6,
      'tanggal': DateTime(2026, 10, 19).toIso8601String(),
      'nama': 'Pak Johan Efendi',
      'rt': 'RT 05',
      'kepalaKeluarga': 'Johan Efendi',
      'anggotaKeluarga': 'Johan Efendi, Lestari Efendi, Bagus Efendi',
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

  static const String _wargaMasterPrefKey = 'jentikcare_warga_master_v1';
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<void> _buatDanIsiTabelWargaMaster(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS warga_master (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        rt TEXT NOT NULL,
        kepalaKeluarga TEXT NOT NULL,
        anggotaKeluarga TEXT NOT NULL
      )
    ''');

    final countResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM warga_master',
    );
    final total = (countResult.first['total'] as num?)?.toInt() ?? 0;
    if (total == 0) {
      for (final warga in daftarWargaDadapsari) {
        await db.insert('warga_master', warga.toMap());
      }
    }
  }

  Future<Database> _initDb() async {
    final folder = await getDatabasesPath();
    final path = p.join(folder, 'jentikcare.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pemeriksaan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT NOT NULL,
            nama TEXT NOT NULL,
            rt TEXT NOT NULL,
            kepalaKeluarga TEXT NOT NULL,
            anggotaKeluarga TEXT NOT NULL,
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

        await _buatDanIsiTabelWargaMaster(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.transaction((txn) async {
            await txn.execute('''
              CREATE TABLE pemeriksaan_new (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                tanggal TEXT NOT NULL,
                nama TEXT NOT NULL,
                rt TEXT NOT NULL,
                kepalaKeluarga TEXT NOT NULL,
                anggotaKeluarga TEXT NOT NULL,
                kader TEXT NOT NULL,
                jumlahDiperiksa INTEGER NOT NULL,
                jumlahPositif INTEGER NOT NULL,
                jenisPenampungan TEXT NOT NULL,
                tindakan TEXT NOT NULL,
                catatan TEXT
              )
            ''');

            await txn.execute('''
              INSERT INTO pemeriksaan_new (
                id,
                tanggal,
                nama,
                rt,
                kepalaKeluarga,
                anggotaKeluarga,
                kader,
                jumlahDiperiksa,
                jumlahPositif,
                jenisPenampungan,
                tindakan,
                catatan
              )
              SELECT
                id,
                tanggal,
                namaKK,
                rt,
                namaKK,
                '',
                kader,
                jumlahDiperiksa,
                jumlahPositif,
                jenisPenampungan,
                tindakan,
                catatan
              FROM pemeriksaan
            ''');

            await txn.execute('DROP TABLE pemeriksaan');
            await txn.execute(
              'ALTER TABLE pemeriksaan_new RENAME TO pemeriksaan',
            );
          });
        }
        if (oldVersion < 3) {
          await _buatDanIsiTabelWargaMaster(db);
        }
      },
    );
  }

  Future<List<WargaMaster>> _ambilWargaMasterPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_wargaMasterPrefKey);
    if (raw == null) {
      final seed = daftarWargaDadapsari.map((w) => w.toMap()).toList();
      await prefs.setString(_wargaMasterPrefKey, jsonEncode(seed));
      return List<WargaMaster>.from(daftarWargaDadapsari);
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => WargaMaster.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _simpanWargaMasterPrefs(List<WargaMaster> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _wargaMasterPrefKey,
      jsonEncode(list.map((w) => w.toMap()).toList()),
    );
  }

  Future<List<WargaMaster>> ambilSemuaWargaMaster() async {
    if (!kIsWeb) {
      try {
        final db = await database;
        final rows = await db.query('warga_master', orderBy: 'id ASC');
        if (rows.isEmpty) {
          await _buatDanIsiTabelWargaMaster(db);
          final seededRows = await db.query('warga_master', orderBy: 'id ASC');
          return seededRows.map(WargaMaster.fromMap).toList();
        }
        return rows.map(WargaMaster.fromMap).toList();
      } catch (_) {
        // Fallback jika dijalankan di Desktop tanpa sqflite ffi / Web
      }
    }
    return _ambilWargaMasterPrefs();
  }

  List<WargaMaster> bentukEntriKeluargaBaru({
    required String rt,
    required String kepalaKeluarga,
    required String anggotaKeluargaText,
  }) {
    final kk = kepalaKeluarga.trim();
    final anggotaList = anggotaKeluargaText
        .split(RegExp(r'[,\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final semuaNama = <String>[];
    if (kk.isNotEmpty) {
      semuaNama.add(kk);
    }
    for (final anggota in anggotaList) {
      final sudahAda = semuaNama.any(
        (n) => n.toLowerCase() == anggota.toLowerCase(),
      );
      if (!sudahAda) {
        semuaNama.add(anggota);
      }
    }

    final gabunganAnggota = semuaNama.join(', ');
    return semuaNama
        .map(
          (nama) => WargaMaster(
            nama: nama,
            rt: rt.trim(),
            kepalaKeluarga: kk,
            anggotaKeluarga: gabunganAnggota,
          ),
        )
        .toList();
  }

  Future<int> tambahKeluargaWargaMaster({
    required String rt,
    required String kepalaKeluarga,
    required String anggotaKeluargaText,
  }) async {
    final entriBaru = bentukEntriKeluargaBaru(
      rt: rt,
      kepalaKeluarga: kepalaKeluarga,
      anggotaKeluargaText: anggotaKeluargaText,
    );
    if (entriBaru.isEmpty) return 0;

    if (!kIsWeb) {
      try {
        final db = await database;
        await db.transaction((txn) async {
          for (final warga in entriBaru) {
            final existing = await txn.query(
              'warga_master',
              where: 'LOWER(nama) = ?',
              whereArgs: [warga.nama.toLowerCase()],
              limit: 1,
            );
            if (existing.isEmpty) {
              await txn.insert('warga_master', warga.toMap());
            } else {
              await txn.update(
                'warga_master',
                warga.toMap(),
                where: 'id = ?',
                whereArgs: [existing.first['id']],
              );
            }
          }
        });
        return entriBaru.length;
      } catch (_) {
        // Fallback jika dijalankan di Desktop tanpa sqflite ffi / Web
      }
    }

    final list = await _ambilWargaMasterPrefs();
    for (final warga in entriBaru) {
      final idx = list.indexWhere(
        (item) => item.nama.toLowerCase() == warga.nama.toLowerCase(),
      );
      if (idx == -1) {
        list.add(warga);
      } else {
        list[idx] = warga;
      }
    }
    await _simpanWargaMasterPrefs(list);
    return entriBaru.length;
  }
}
