import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/database/database_helper.dart';

void main() {
  test('initial seed contains 27 uninspected Dadapsari residents', () {
    final seed = getInitialSeedData();

    expect(seed, hasLength(27));
    expect(seed.map((row) => row['rt']).toSet(), {
      'RT 01',
      'RT 02',
      'RT 03',
      'RT 04',
    });

    for (final row in seed) {
      expect(row['namaKK'], isNotEmpty);
      expect(row['alamat'], contains('No.'));
      expect(row['alamat'], contains('Kel. Dadapsari, Semarang Utara'));
      expect(row['jumlahDiperiksa'], 0);
      expect(row['jumlahPositif'], 0);
      expect(jsonDecode(row['jenisPenampungan'] as String), isEmpty);
      expect(row['tindakan'], 'Belum Diperiksa');
    }
  });
}
