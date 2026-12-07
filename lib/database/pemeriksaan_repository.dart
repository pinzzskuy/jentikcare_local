import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pemeriksaan.dart';
import 'database_helper.dart';

class PemeriksaanRepository {
  final _helper = DatabaseHelper.instance;
  static const String _webStorageKey = 'jentikcare_web_db_v1';

  Future<List<Map<String, dynamic>>> _getWebRows() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webStorageKey);
    if (raw == null) {
      final seed = getInitialSeedData();
      await prefs.setString(_webStorageKey, jsonEncode(seed));
      return seed;
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    final rows = decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    if (rows.isEmpty) {
      final seed = getInitialSeedData();
      await prefs.setString(_webStorageKey, jsonEncode(seed));
      return seed;
    }
    return rows;
  }

  Future<void> _saveWebRows(List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webStorageKey, jsonEncode(rows));
  }

  Future<List<Pemeriksaan>> semua() async {
    if (!kIsWeb) {
      try {
        final db = await _helper.database;
        final rows = await db.query('pemeriksaan', orderBy: 'id DESC');
        return rows.map(Pemeriksaan.fromMap).toList();
      } catch (_) {
        // Fallback jika dijalankan di Desktop tanpa sqflite ffi
      }
    }
    final rows = await _getWebRows();
    final list = rows.map(Pemeriksaan.fromMap).toList();
    list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return list;
  }

  Future<int> tambah(Pemeriksaan p) async {
    if (!kIsWeb) {
      try {
        final db = await _helper.database;
        return await db.insert('pemeriksaan', p.toMap());
      } catch (_) {}
    }
    final rows = await _getWebRows();
    int maxId = 0;
    for (final r in rows) {
      final currentId = (r['id'] as num?)?.toInt() ?? 0;
      if (currentId > maxId) maxId = currentId;
    }
    final newId = maxId + 1;
    final map = p.toMap();
    map['id'] = newId;
    rows.add(map);
    await _saveWebRows(rows);
    return newId;
  }

  Future<int> ubah(Pemeriksaan p) async {
    if (!kIsWeb) {
      try {
        final db = await _helper.database;
        return await db.update(
          'pemeriksaan',
          p.toMap(),
          where: 'id = ?',
          whereArgs: [p.id],
        );
      } catch (_) {}
    }
    final rows = await _getWebRows();
    final idx = rows.indexWhere((r) => r['id'] == p.id);
    if (idx != -1) {
      rows[idx] = p.toMap();
      await _saveWebRows(rows);
      return 1;
    }
    return 0;
  }

  Future<int> hapus(int id) async {
    if (!kIsWeb) {
      try {
        final db = await _helper.database;
        return await db.delete('pemeriksaan', where: 'id = ?', whereArgs: [id]);
      } catch (_) {}
    }
    final rows = await _getWebRows();
    rows.removeWhere((r) => r['id'] == id);
    await _saveWebRows(rows);
    return 1;
  }
}
