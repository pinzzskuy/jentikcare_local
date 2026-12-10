import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/models/pemeriksaan.dart';
import 'package:jentikcare_local/models/warga_master.dart';
import 'package:jentikcare_local/screens/form_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'selecting a resident auto-fills RT, kepala keluarga, and anggota keluarga',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: FormPage()));
      await tester.pumpAndSettle();

      expect(find.text('Pilih nama warga Kel. Dadapsari'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();

      final targetWarga = daftarWargaDadapsari.firstWhere(
        (w) => w.nama == 'Darmiati',
      );
      await tester.scrollUntilVisible(
        find.text(targetWarga.nama),
        120,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text(targetWarga.nama).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(targetWarga.nama).last);
      await tester.pumpAndSettle();

      final rtFieldState = tester.state<FormFieldState<String>>(
        find.byType(DropdownButtonFormField<String>).at(1),
      );
      expect(rtFieldState.value, targetWarga.rt);
      expect(find.text('Nama Kepala Keluarga *'), findsNothing);
      expect(find.text('Anggota Keluarga'), findsNothing);
    },
  );

  testWidgets('manual input mode renders 3 registration fields only', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FormPage(isManualInput: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tambah Warga Baru'), findsOneWidget);
    expect(find.text('Nama Kepala Keluarga *'), findsOneWidget);
    expect(find.text('Anggota Keluarga'), findsOneWidget);
    expect(find.text('Simpan ke Daftar Warga'), findsOneWidget);
    expect(find.text('Wadah Diperiksa *'), findsNothing);
    expect(find.text('Tindakan yang Dilakukan *'), findsNothing);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
  });

  testWidgets('supports editing existing resident data not in initial list', (
    WidgetTester tester,
  ) async {
    final legacyData = Pemeriksaan(
      id: 1,
      tanggal: DateTime(2026, 10, 20),
      nama: 'Pak Tommy Aryatama',
      rt: 'RT 02',
      kepalaKeluarga: 'Tommy Aryatama',
      anggotaKeluarga: 'Tommy Aryatama, Rina Aryatama',
      kader: 'Kader Maya',
      jumlahDiperiksa: 2,
      jumlahPositif: 0,
      jenisPenampungan: const ['Bak Mandi', 'Tandon Air'],
      tindakan: 'Edukasi 3M Plus',
      catatan: 'Bak mandi bersih',
    );

    await tester.pumpWidget(MaterialApp(home: FormPage(editData: legacyData)));
    await tester.pumpAndSettle();

    expect(find.text('Pak Tommy Aryatama'), findsOneWidget);
    expect(find.text('Nama Kepala Keluarga *'), findsNothing);
    expect(find.text('Anggota Keluarga'), findsNothing);
    expect(find.text('Edukasi 3M Plus'), findsOneWidget);
  });

  testWidgets('container chips auto-update count and tindakan dropdown works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FormPage()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Tandon Air'));
    await tester.tap(find.widgetWithText(FilterChip, 'Tandon Air'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);

    await tester.ensureVisible(find.text('Belum Diperiksa'));
    await tester.tap(find.text('Belum Diperiksa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pemberian Abate (Abatisasi)').last);
    await tester.pumpAndSettle();

    expect(find.text('Pemberian Abate (Abatisasi)'), findsOneWidget);
  });
}
