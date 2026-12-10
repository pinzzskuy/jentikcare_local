import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../database/pemeriksaan_repository.dart';
import '../models/pemeriksaan.dart';
import '../models/warga_master.dart';
import 'screen_utils.dart';

class FormPage extends StatefulWidget {
  final Pemeriksaan? editData;
  final bool isManualInput;

  const FormPage({super.key, this.editData, this.isManualInput = false});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _rtFieldKey = GlobalKey<FormFieldState<String>>();
  final _repo = PemeriksaanRepository();
  final _dbHelper = DatabaseHelper.instance;

  late final TextEditingController _kepalaKeluargaController;
  late final TextEditingController _anggotaKeluargaController;
  late final TextEditingController _penampunganController;
  late final TextEditingController _positifCountController;
  late final TextEditingController _namaKaderController;
  late final TextEditingController _tindakanController;
  late final TextEditingController _catatanController;

  List<WargaMaster> _daftarWargaMaster = List<WargaMaster>.from(
    daftarWargaDadapsari,
  );
  String? _namaDipilih;
  late DateTime _tanggalDipilih;
  String _rtDipilih = 'RT 01';
  final List<String> _jenisPenampunganDipilih = [];

  final List<String> _daftarOpsiRt = [
    'RT 01',
    'RT 02',
    'RT 03',
    'RT 04',
    'RT 05',
    'RT 06',
  ];
  final List<String> _daftarOpsiWadah = [
    'Bak Mandi',
    'Tandon Air',
    'Drum Air',
    'Pot Bunga',
    'Ban Bekas',
    'Dispenser',
    'Talang Air',
  ];
  final List<String> _daftarOpsiTindakan = [
    'Belum Diperiksa',
    'Edukasi 3M Plus',
    'Pemberian Abate (Abatisasi)',
    'Pengurasan & Pembersihan Wadah',
    'Rujukan Fogging',
  ];

  bool get _isEdit => widget.editData != null;
  bool get _isTambahManual => widget.isManualInput && !_isEdit;

  @override
  void initState() {
    super.initState();
    final d = widget.editData;
    _tanggalDipilih = d?.tanggal ?? DateTime.now();
    _rtDipilih = (d != null && _daftarOpsiRt.contains(d.rt)) ? d.rt : 'RT 01';
    if (d != null) {
      _jenisPenampunganDipilih.addAll(d.jenisPenampungan);
    } else {
      _jenisPenampunganDipilih.add('Bak Mandi');
    }

    _kepalaKeluargaController = TextEditingController(
      text: d?.kepalaKeluarga ?? '',
    );
    _anggotaKeluargaController = TextEditingController(
      text: d?.anggotaKeluarga ?? '',
    );
    _namaDipilih = (d != null && d.nama.trim().isNotEmpty) ? d.nama : null;
    _penampunganController = TextEditingController(
      text: d != null
          ? '${d.jumlahDiperiksa}'
          : '${_jenisPenampunganDipilih.length}',
    );
    _positifCountController = TextEditingController(
      text: d != null ? '${d.jumlahPositif}' : '0',
    );
    _namaKaderController = TextEditingController(
      text: d?.kader ?? 'Kader Maya',
    );
    _tindakanController = TextEditingController(
      text: d?.tindakan ?? 'Belum Diperiksa',
    );
    _catatanController = TextEditingController(text: d?.catatan ?? '');

    if (!_isEdit && !_isTambahManual) {
      _muatPreferensiKader();
    }
    if (!_isTambahManual) {
      _muatDaftarWargaMaster();
    }
  }

  Future<void> _muatPreferensiKader() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final namaPetugas = prefs.getString('namaPetugas');
    if (namaPetugas != null && namaPetugas.isNotEmpty) {
      _namaKaderController.text = namaPetugas;
    }
  }

  Future<void> _muatDaftarWargaMaster() async {
    final hasil = await _dbHelper.ambilSemuaWargaMaster();
    if (!mounted || hasil.isEmpty) return;
    setState(() {
      _daftarWargaMaster = hasil;
    });
  }

  @override
  void dispose() {
    _kepalaKeluargaController.dispose();
    _anggotaKeluargaController.dispose();
    _penampunganController.dispose();
    _positifCountController.dispose();
    _namaKaderController.dispose();
    _tindakanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  WargaMaster? _cariWargaMaster(String nama) {
    for (final warga in _daftarWargaMaster) {
      if (warga.nama == nama) return warga;
    }
    return null;
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() => _tanggalDipilih = picked);
    }
  }

  Future<void> _simpanManualMaster() async {
    if (!_formKey.currentState!.validate()) return;

    await _dbHelper.tambahKeluargaWargaMaster(
      rt: _rtDipilih,
      kepalaKeluarga: _kepalaKeluargaController.text,
      anggotaKeluargaText: _anggotaKeluargaController.text,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Berhasil menambahkan warga & anggota keluarga ke daftar pilihan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _simpanForm() async {
    if (_isTambahManual) {
      await _simpanManualMaster();
      return;
    }

    if (_formKey.currentState!.validate()) {
      if (_jenisPenampunganDipilih.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Pilih minimal 1 jenis penampungan air yang diperiksa.',
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final diperiksa = int.parse(_penampunganController.text.trim());
      final positifCount = int.parse(_positifCountController.text.trim());
      final adaJentik = positifCount > 0;

      final namaDipilih = (_namaDipilih ?? '').trim();
      final wargaMaster = _cariWargaMaster(namaDipilih);
      final kepalaKeluarga = _kepalaKeluargaController.text.trim().isNotEmpty
          ? _kepalaKeluargaController.text.trim()
          : (wargaMaster?.kepalaKeluarga ?? namaDipilih);
      final anggotaKeluarga = _anggotaKeluargaController.text.trim().isNotEmpty
          ? _anggotaKeluargaController.text.trim()
          : (wargaMaster?.anggotaKeluarga ?? '');

      final pemeriksaan = Pemeriksaan(
        id: widget.editData?.id,
        tanggal: _tanggalDipilih,
        nama: namaDipilih,
        rt: _rtDipilih,
        kepalaKeluarga: kepalaKeluarga,
        anggotaKeluarga: anggotaKeluarga,
        kader: _namaKaderController.text.trim(),
        jumlahDiperiksa: diperiksa,
        jumlahPositif: positifCount,
        jenisPenampungan: List<String>.from(_jenisPenampunganDipilih),
        tindakan: _tindakanController.text.trim(),
        catatan: _catatanController.text.trim().isEmpty
            ? (adaJentik
                  ? 'Ditemukan jentik pada penampungan air'
                  : 'Penampungan air bersih dan tertutup')
            : _catatanController.text.trim(),
      );

      if (_isEdit) {
        await _repo.ubah(pemeriksaan);
      } else {
        await _repo.tambah(pemeriksaan);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isEdit
                      ? 'Perubahan data ${pemeriksaan.nama} berhasil disimpan!'
                      : 'Data pemeriksaan ${pemeriksaan.nama} berhasil disimpan!',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pop(context, pemeriksaan);
    }
  }

  List<String> _buildOpsiNamaWarga() {
    final seen = <String>{};
    final opsi = <String>[];
    for (final warga in _daftarWargaMaster) {
      final nama = warga.nama.trim();
      if (nama.isNotEmpty && seen.add(nama)) {
        opsi.add(nama);
      }
    }
    if (_namaDipilih != null &&
        _namaDipilih!.isNotEmpty &&
        seen.add(_namaDipilih!)) {
      opsi.insert(0, _namaDipilih!);
    }
    return opsi;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    final labelColor = isDark ? Colors.grey.shade200 : Colors.grey.shade800;

    final int currentPositif =
        int.tryParse(_positifCountController.text.trim()) ?? 0;
    final bool statusPositifOtomatis = currentPositif > 0;
    final tindakanSaatIni = _tindakanController.text;
    final opsiTindakan = List<String>.from(_daftarOpsiTindakan);
    if (!opsiTindakan.contains(tindakanSaatIni)) {
      opsiTindakan.add(tindakanSaatIni);
    }
    final opsiNamaWarga = _buildOpsiNamaWarga();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.green.shade300 : Colors.green.shade900,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit
              ? 'Edit Pemeriksaan Jentik'
              : (_isTambahManual
                    ? 'Tambah Warga Baru'
                    : 'Catat Pemeriksaan Jentik'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.green.shade300 : Colors.green.shade900,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: isDark ? Colors.green.shade900 : Colors.green.shade100,
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.green.shade900.withValues(alpha: 0.35)
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? Colors.green.shade700
                        : Colors.green.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: isDark
                          ? Colors.green.shade300
                          : Colors.green.shade800,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isTambahManual
                            ? 'Daftarkan kepala keluarga dan anggota keluarga baru ke daftar pilihan warga Kelurahan Dadapsari.'
                            : 'Pastikan seluruh data warga di wilayah Kelurahan Dadapsari terisi dengan akurat.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.green.shade200
                              : Colors.green.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (_isTambahManual) ...[
                Text(
                  'Wilayah RT *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: _rtFieldKey,
                  initialValue: _rtDipilih,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Pilih RT',
                    prefixIcon: Icons.map_outlined,
                  ),
                  items: _daftarOpsiRt
                      .map(
                        (rt) => DropdownMenuItem(
                          value: rt,
                          child: Text(
                            rt,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _rtDipilih = val);
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Wilayah RT wajib dipilih';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Nama Kepala Keluarga *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _kepalaKeluargaController,
                  cursorColor: Colors.green.shade700,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Contoh: Hendra Wijaya',
                    prefixIcon: Icons.family_restroom_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama kepala keluarga wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Anggota Keluarga',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _anggotaKeluargaController,
                  cursorColor: Colors.green.shade700,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText:
                        'Pisahkan dengan koma (,) atau baris baru\nContoh: Siti Aminah, Budi Santoso',
                    prefixIcon: Icons.groups_outlined,
                  ),
                ),
                const SizedBox(height: 28),
              ] else ...[
                Text(
                  'Tanggal Pemeriksaan *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pilihTanggal,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? Colors.green.shade800
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatTanggalSingkat(_tanggalDipilih),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Nama Warga *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _namaDipilih,
                  isExpanded: true,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Pilih nama warga Kel. Dadapsari',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  items: opsiNamaWarga
                      .map(
                        (nama) => DropdownMenuItem(
                          value: nama,
                          child: Text(nama, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _namaDipilih = value;
                      if (value != null) {
                        final warga = _cariWargaMaster(value);
                        if (warga != null) {
                          _rtDipilih = _daftarOpsiRt.contains(warga.rt)
                              ? warga.rt
                              : 'RT 01';
                          _rtFieldKey.currentState?.didChange(_rtDipilih);
                          _kepalaKeluargaController.text =
                              warga.kepalaKeluarga;
                          _anggotaKeluargaController.text =
                              warga.anggotaKeluarga;
                        }
                      }
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama warga wajib dipilih';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Wilayah RT *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: _rtFieldKey,
                  initialValue: _rtDipilih,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Pilih RT',
                    prefixIcon: Icons.map_outlined,
                  ),
                  items: _daftarOpsiRt
                      .map(
                        (rt) => DropdownMenuItem(
                          value: rt,
                          child: Text(
                            rt,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _rtDipilih = val);
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Wilayah RT wajib dipilih';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wadah Diperiksa *',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: labelColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _penampunganController,
                            cursorColor: Colors.green.shade700,
                            keyboardType: TextInputType.number,
                            decoration: _buildInputDecoration(
                              isDark: isDark,
                              hintText: 'Total titik',
                              prefixIcon: Icons.water_drop_outlined,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Wajib diisi';
                              }
                              final n = int.tryParse(value.trim());
                              if (n == null || n < 0) {
                                return 'Angka ≥ 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Positif Jentik *',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: labelColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _positifCountController,
                            cursorColor: Colors.green.shade700,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: _buildInputDecoration(
                              isDark: isDark,
                              hintText: 'Titik positif',
                              prefixIcon: Icons.bug_report_outlined,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Wajib diisi';
                              }
                              final pos = int.tryParse(value.trim());
                              final dip = int.tryParse(
                                _penampunganController.text.trim(),
                              );
                              if (pos == null || pos < 0) {
                                return 'Angka ≥ 0';
                              }
                              if (dip != null && pos > dip) {
                                return 'Melebihi diperiksa ($dip)';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Jenis Penampungan Air Diperiksa *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _daftarOpsiWadah.map((wadah) {
                    final dipilih = _jenisPenampunganDipilih.contains(wadah);
                    return FilterChip(
                      label: Text(
                        wadah,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: dipilih
                              ? Colors.white
                              : (isDark
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade800),
                        ),
                      ),
                      selected: dipilih,
                      selectedColor: Colors.green.shade700,
                      checkmarkColor: Colors.white,
                      backgroundColor: cardBg,
                      side: BorderSide(
                        color: dipilih
                            ? Colors.green.shade700
                            : (isDark
                                  ? Colors.green.shade800
                                  : Colors.grey.shade300),
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _jenisPenampunganDipilih.add(wadah);
                          } else {
                            _jenisPenampunganDipilih.remove(wadah);
                          }
                          _penampunganController.text =
                              '${_jenisPenampunganDipilih.length}';
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Text(
                  'Tindakan yang Dilakukan *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: tindakanSaatIni,
                  isExpanded: true,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Pilih tindakan',
                    prefixIcon: Icons.medical_services_outlined,
                  ),
                  items: opsiTindakan
                      .map(
                        (tindakan) => DropdownMenuItem(
                          value: tindakan,
                          child: Text(tindakan),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _tindakanController.text = value;
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tindakan pemeriksaan wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Nama Kader Pemeriksa *',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _namaKaderController,
                  cursorColor: Colors.green.shade700,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText: 'Nama kader yang melakukan pemantauan',
                    prefixIcon: Icons.badge_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama kader pemeriksa wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Catatan Kondisi Temuan (Opsional)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _catatanController,
                  cursorColor: Colors.green.shade700,
                  maxLines: 2,
                  decoration: _buildInputDecoration(
                    isDark: isDark,
                    hintText:
                        'Misal: Tandon diberi bubuk abate, ban bekas ditutup',
                    prefixIcon: Icons.note_alt_outlined,
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  decoration: BoxDecoration(
                    color: statusPositifOtomatis
                        ? (isDark
                              ? Colors.red.shade900.withValues(alpha: 0.3)
                              : Colors.red.shade50)
                        : (isDark
                              ? Colors.green.shade900.withValues(alpha: 0.3)
                              : Colors.green.shade50),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: statusPositifOtomatis
                          ? Colors.red.shade300
                          : Colors.green.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      title: Text(
                        'Status Keberadaan Jentik',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: statusPositifOtomatis
                              ? (isDark
                                    ? Colors.red.shade300
                                    : Colors.red.shade900)
                              : (isDark
                                    ? Colors.green.shade300
                                    : Colors.green.shade900),
                        ),
                      ),
                      subtitle: Text(
                        statusPositifOtomatis
                            ? 'Positif: Ditemukan $currentPositif wadah positif jentik aktif'
                            : 'Aman: Tidak ditemukan jentik (0 positif)',
                        style: TextStyle(
                          fontSize: 12,
                          color: statusPositifOtomatis
                              ? (isDark
                                    ? Colors.red.shade200
                                    : Colors.red.shade800)
                              : (isDark
                                    ? Colors.green.shade200
                                    : Colors.green.shade800),
                        ),
                      ),
                      value: statusPositifOtomatis,
                      activeThumbColor: Colors.red.shade700,
                      activeTrackColor: Colors.red.shade200,
                      inactiveThumbColor: Colors.green.shade700,
                      inactiveTrackColor: Colors.green.shade200,
                      onChanged: (bool val) {
                        setState(() {
                          if (val) {
                            if (currentPositif == 0) {
                              _positifCountController.text = '1';
                            }
                          } else {
                            _positifCountController.text = '0';
                          }
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],

              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _simpanForm,
                  icon: const Icon(Icons.save_rounded, size: 20),
                  label: Text(
                    _isEdit
                        ? 'Simpan Perubahan Data'
                        : (_isTambahManual
                              ? 'Simpan ke Daftar Warga'
                              : 'Simpan Data Pemeriksaan'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required bool isDark,
    required String hintText,
    required IconData prefixIcon,
  }) {
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      prefixIcon: Icon(prefixIcon, color: Colors.green.shade700, size: 20),
      filled: true,
      fillColor: cardBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? Colors.green.shade800 : Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? Colors.green.shade800 : Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.green.shade700, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700, width: 1.8),
      ),
    );
  }
}
