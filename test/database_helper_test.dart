import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/database/database_helper.dart';
import 'package:jentikcare_local/models/warga_master.dart';

void main() {
  test('initial seed restores the 6 original sample inspection records', () {
    final seed = getInitialSeedData();

    expect(seed, hasLength(6));
    expect(seed.first['nama'], 'Pak Tommy Aryatama');
    for (final row in seed) {
      expect(row['nama'], isNotEmpty);
      expect(row['rt'], isNotEmpty);
      expect(row['kepalaKeluarga'], isNotEmpty);
      expect(row['anggotaKeluarga'], isNotEmpty);
      expect(row.containsKey('alamat'), isFalse);
      expect(jsonDecode(row['jenisPenampungan'] as String), isNotEmpty);
    }
  });

  test('master list contains 27 Dadapsari residents across RT 01-06', () {
    expect(daftarWargaDadapsari, hasLength(27));
    expect(daftarWargaDadapsari.map((w) => w.nama).toSet(), hasLength(27));
    expect(daftarWargaDadapsari.map((w) => w.rt).toSet(), {
      'RT 01',
      'RT 02',
      'RT 03',
      'RT 04',
      'RT 05',
      'RT 06',
    });

    for (final warga in daftarWargaDadapsari) {
      expect(warga.kepalaKeluarga, isNotEmpty);
      expect(warga.anggotaKeluarga, isNotEmpty);
    }
  });
}
