import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/pemeriksaan_repository.dart';
import '../models/pemeriksaan.dart';
import 'detail_page.dart';
import 'form_page.dart';
import 'screen_utils.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repo = PemeriksaanRepository();
  final _searchController = TextEditingController();

  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  List<Pemeriksaan> _semuaData = [];
  bool _isLoading = true;

  String _namaPetugas = 'Kader Maya';
  String _wilayah = 'Kel. Dadapsari, Semarang Utara';

  String _queryCari = '';
  String _filterRt = 'Semua RT';
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
    _muatSemuaData();
  }

  Future<void> _muatSemuaData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataDb = await _repo.semua();
      if (!mounted) return;
      setState(() {
        _namaPetugas = prefs.getString('namaPetugas') ?? 'Kader Maya';
        _wilayah =
            prefs.getString('wilayah') ?? 'Kel. Dadapsari, Semarang Utara';
        _semuaData = dataDb;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _formatDate(DateTime dt) {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final namaHari = hari[dt.weekday - 1];
    final namaBulan = bulan[dt.month - 1];
    return '$namaHari, ${dt.day} $namaBulan ${dt.year}';
  }

  List<Pemeriksaan> get _dataTersaring {
    final q = _queryCari.toLowerCase();
    return _semuaData.where((item) {
      final cocokNama =
          item.nama.toLowerCase().contains(q) ||
          item.kepalaKeluarga.toLowerCase().contains(q) ||
          item.anggotaKeluarga.toLowerCase().contains(q);
      final cocokRt = _filterRt == 'Semua RT' || item.rt == _filterRt;
      final cocokStatus =
          _filterStatus == 'Semua' ||
          (_filterStatus == 'Positif' && item.positif) ||
          (_filterStatus == 'Aman' && !item.positif);
      return cocokNama && cocokRt && cocokStatus;
    }).toList();
  }

  List<String> get _daftarRtTersedia {
    final setRt = <String>{
      'Semua RT',
      'RT 01',
      'RT 02',
      'RT 03',
      'RT 04',
      'RT 05',
      'RT 06',
    };
    for (final item in _semuaData) {
      setRt.add(item.rt);
    }
    return setRt.toList();
  }

  int _hitungAnggota(String anggota) {
    return anggota
        .split(RegExp(r'[,\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    final borderGreen = isDark ? Colors.green.shade800 : Colors.green.shade200;

    final total = _semuaData.length;
    final positif = _semuaData.where((r) => r.positif).length;
    final negatif = total - positif;
    final persentase = total > 0
        ? ((positif / total) * 100).toStringAsFixed(1)
        : '0';
    final abjValue = total > 0 ? (negatif / total) * 100 : 0.0;
    final abj = total > 0 ? abjValue.toStringAsFixed(1) : '0';
    final abjAman = total > 0 && abjValue >= 95.0;

    final listTampil = _dataTersaring;

    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'fab_tambah_manual',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FormPage(isManualInput: true),
                ),
              );
              if (!mounted) return;
              _muatSemuaData();
            },
            backgroundColor: isDark
                ? const Color(0xFF1F2E23)
                : Colors.green.shade50,
            foregroundColor: isDark
                ? Colors.green.shade300
                : Colors.green.shade900,
            elevation: 2,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text(
              'Tambah Manual (Warga Baru)',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'fab_tambah_pantauan',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FormPage(isManualInput: false),
                ),
              );
              if (!mounted) return;
              _muatSemuaData();
            },
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            elevation: 3,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tambah Pantauan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.green.shade700,
          onRefresh: _muatSemuaData,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ==========================================
                // HEADER ATAS: BRANDING & LIVE CLOCK / DATE
                // ==========================================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.green.shade900.withValues(
                                          alpha: 0.4,
                                        )
                                      : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: borderGreen),
                                ),
                                child: Icon(
                                  Icons.pest_control_rounded,
                                  size: 18,
                                  color: isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'JentikCare',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  color: isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _wilayah,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderGreen, width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withValues(alpha: 0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _formatTime(_now),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: isDark
                                          ? Colors.green.shade300
                                          : Colors.green.shade900,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(_now),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),

                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderGreen),
                          ),
                          child: IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.bar_chart_rounded,
                              size: 18,
                              color: isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade900,
                            ),
                            tooltip: 'Rekap per RT',
                            onPressed: () {
                              Navigator.pushNamed(context, '/rekap');
                            },
                          ),
                        ),
                        const SizedBox(width: 6),

                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderGreen),
                          ),
                          child: IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.settings_outlined,
                              size: 18,
                              color: isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade900,
                            ),
                            tooltip: 'Pengaturan',
                            onPressed: () async {
                              await Navigator.pushNamed(context, '/settings');
                              if (!mounted) return;
                              _muatSemuaData();
                            },
                          ),
                        ),
                        const SizedBox(width: 6),

                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderGreen),
                          ),
                          child: IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade900,
                            ),
                            tooltip: 'Kembali ke Login',
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/');
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // ==========================================
                // CARD TARGET & ABJ DI TENGAH ATAS
                // ==========================================
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderGreen, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.green.shade900.withValues(
                                        alpha: 0.4,
                                      )
                                    : Colors.green.shade50,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: borderGreen),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.radar_rounded,
                                    size: 15,
                                    color: isDark
                                        ? Colors.green.shade300
                                        : Colors.green.shade800,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'PEMANTAUAN WILAYAH DADAPSARI',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.green.shade300
                                            : Colors.green.shade900,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _namaPetugas,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.green.shade400
                                  : Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              isDark: isDark,
                              label: 'Target Rumah',
                              nilai: '$total / $targetPemeriksaanRumah',
                              keterangan: 'Pemeriksaan Selesai',
                              icon: Icons.home_work_outlined,
                              accentColor: isDark
                                  ? Colors.green.shade400
                                  : Colors.green.shade800,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoCard(
                              isDark: isDark,
                              label: 'Bebas Jentik (ABJ)',
                              nilai: '$abj%',
                              keterangan: 'Standar Nasional ≥ 95%',
                              icon: Icons.health_and_safety_outlined,
                              accentColor: abjAman
                                  ? (isDark
                                        ? Colors.green.shade400
                                        : Colors.green.shade800)
                                  : Colors.red.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ==========================================
                // 3 KARTU RINGKASAN
                // ==========================================
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Diperiksa',
                        nilai: '$total',
                        sublabel: 'Total Rumah',
                        bgColor: Colors.green.shade700,
                        textColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Positif',
                        nilai: '$positif',
                        sublabel: 'Ada Jentik',
                        bgColor: Colors.red.shade600,
                        textColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Persentase',
                        nilai: '$persentase%',
                        sublabel: 'Rasio Temuan',
                        bgColor: cardBg,
                        textColor: isDark
                            ? Colors.green.shade300
                            : Colors.green.shade900,
                        borderColor: Colors.green.shade300,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ==========================================
                // PENCARIAN NAMA KK & FILTER RT + STATUS
                // ==========================================
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _queryCari = val),
                  cursorColor: Colors.green.shade700,
                  decoration: InputDecoration(
                    hintText: 'Cari nama warga / kepala keluarga...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: Colors.green.shade700,
                      size: 20,
                    ),
                    suffixIcon: _queryCari.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _queryCari = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: cardBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderGreen),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderGreen),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.green.shade700,
                        width: 1.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderGreen),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _daftarRtTersedia.contains(_filterRt)
                              ? _filterRt
                              : 'Semua RT',
                          isDense: true,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.green.shade300
                                : Colors.green.shade900,
                          ),
                          items: _daftarRtTersedia
                              .map(
                                (rt) => DropdownMenuItem(
                                  value: rt,
                                  child: Text(rt),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _filterRt = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['Semua', 'Aman', 'Positif'].map((status) {
                            final selected = _filterStatus == status;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : (isDark
                                              ? Colors.grey.shade300
                                              : Colors.grey.shade800),
                                  ),
                                ),
                                selected: selected,
                                selectedColor: status == 'Positif'
                                    ? Colors.red.shade600
                                    : Colors.green.shade700,
                                backgroundColor: cardBg,
                                side: BorderSide(color: borderGreen),
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) =>
                                    setState(() => _filterStatus = status),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ==========================================
                // DAFTAR PEMERIKSAAN (DENGAN ONTAP KE DETAILPAGE)
                // ==========================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Pemeriksaan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.grey.shade900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.green.shade900.withValues(alpha: 0.4)
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderGreen),
                      ),
                      child: Text(
                        '${listTampil.length} Rumah',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.green.shade300
                              : Colors.green.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (listTampil.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderGreen),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          size: 42,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _semuaData.isEmpty
                              ? 'Belum ada data pemeriksaan rumah.\nKetuk "+ Tambah Pantauan" untuk mulai mencatat.'
                              : 'Tidak ada data rumah yang cocok dengan filter pencarian.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: listTampil.length,
                    itemBuilder: (context, i) {
                      final r = listTampil[i];
                      final pos = r.positif;

                      final statusColor = pos
                          ? Colors.red.shade700
                          : Colors.green.shade700;
                      final statusBg = pos
                          ? (isDark
                                ? Colors.red.shade900.withValues(alpha: 0.25)
                                : Colors.red.shade50)
                          : (isDark
                                ? Colors.green.shade900.withValues(alpha: 0.25)
                                : Colors.green.shade50);
                      final statusBorder = pos
                          ? Colors.red.shade300
                          : Colors.green.shade300;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: statusBorder,
                            width: pos ? 1.5 : 1.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (pos ? Colors.red : Colors.green)
                                  .withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(pemeriksaan: r),
                              ),
                            );
                            if (!mounted) return;
                            _muatSemuaData();
                          },
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: statusBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              pos
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 20,
                              color: statusColor,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.nama,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey.shade800
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${r.rt} • ${r.kader}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey.shade300
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Text(
                                '${r.rt} • KK: ${r.kepalaKeluarga}',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (r.anggotaKeluarga.trim().isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Anggota (${_hitungAnggota(r.anggotaKeluarga)}): ${r.anggotaKeluarga.replaceAll('\n', ', ')}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 2),
                              Text(
                                'Penampungan: ${r.jumlahDiperiksa} Titik (${r.jumlahPositif} Positif) • Ketuk untuk detail',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.green.shade400
                                      : Colors.green.shade800,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: statusBorder, width: 1),
                            ),
                            child: Text(
                              pos ? 'Positif' : 'Aman',
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required bool isDark,
    required String label,
    required String nilai,
    required String keterangan,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2E23) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.green.shade800 : Colors.green.shade100,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  nilai,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  keterangan,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String nilai,
    required String sublabel,
    required Color bgColor,
    required Color textColor,
    Color? borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? bgColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: bgColor.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: textColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
