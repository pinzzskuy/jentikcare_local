import 'package:flutter/material.dart';

import '../database/pemeriksaan_repository.dart';
import '../models/pemeriksaan.dart';

class RekapRtPage extends StatefulWidget {
  const RekapRtPage({super.key});

  @override
  State<RekapRtPage> createState() => _RekapRtPageState();
}

class _RekapRtPageState extends State<RekapRtPage> {
  final _repo = PemeriksaanRepository();
  List<Pemeriksaan> _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatRekap();
  }

  Future<void> _muatRekap() async {
    try {
      final rows = await _repo.semua();
      if (!mounted) return;
      setState(() {
        _data = rows;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    final borderGreen = isDark ? Colors.green.shade800 : Colors.green.shade200;

    final Map<String, List<Pemeriksaan>> grupRt = {};
    for (final item in _data) {
      grupRt.putIfAbsent(item.rt, () => []).add(item);
    }
    final daftarRt = grupRt.keys.toList()..sort();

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
          'Rekap ABJ per RT',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.green.shade300 : Colors.green.shade900,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : daftarRt.isEmpty
          ? const Center(
              child: Text('Belum ada data pemeriksaan untuk direkap.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: daftarRt.length,
              itemBuilder: (context, index) {
                final rt = daftarRt[index];
                final listRumah = grupRt[rt]!;
                final total = listRumah.length;
                final pos = listRumah.where((e) => e.positif).length;
                final aman = total - pos;
                final abj = total > 0 ? (aman / total) * 100 : 0.0;
                final memenuhiStandar = abj >= 95.0;

                final statusColor = memenuhiStandar
                    ? Colors.green.shade700
                    : Colors.red.shade700;
                final statusBg = memenuhiStandar
                    ? (isDark
                          ? Colors.green.shade900.withValues(alpha: 0.25)
                          : Colors.green.shade50)
                    : (isDark
                          ? Colors.red.shade900.withValues(alpha: 0.25)
                          : Colors.red.shade50);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: memenuhiStandar
                          ? borderGreen
                          : Colors.red.shade300,
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          rt,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: statusColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diperiksa: $total Rumah',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Aman: $aman • Positif Jentik: $pos',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: memenuhiStandar
                                ? Colors.green.shade300
                                : Colors.red.shade300,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${abj.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              'ABJ',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
