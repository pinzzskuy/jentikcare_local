import 'package:flutter/material.dart';

import '../database/pemeriksaan_repository.dart';
import '../models/pemeriksaan.dart';
import 'form_page.dart';
import 'screen_utils.dart';

class DetailPage extends StatefulWidget {
  final Pemeriksaan pemeriksaan;

  const DetailPage({super.key, required this.pemeriksaan});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _repo = PemeriksaanRepository();
  late Pemeriksaan _data;

  @override
  void initState() {
    super.initState();
    _data = widget.pemeriksaan;
  }

  Future<void> _konfirmasiHapus() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Konfirmasi Hapus',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus data pemeriksaan warga "${_data.nama}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true && _data.id != null) {
      await _repo.hapus(_data.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data pemeriksaan ${_data.nama} telah dihapus.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    final pos = _data.positif;
    final statusColor = pos ? Colors.red.shade700 : Colors.green.shade700;
    final statusBg = pos
        ? (isDark
              ? Colors.red.shade900.withValues(alpha: 0.25)
              : Colors.red.shade50)
        : (isDark
              ? Colors.green.shade900.withValues(alpha: 0.25)
              : Colors.green.shade50);
    final statusBorder = pos ? Colors.red.shade300 : Colors.green.shade300;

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
          'Detail Pemeriksaan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.green.shade300 : Colors.green.shade900,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              color: isDark ? Colors.green.shade300 : Colors.green.shade800,
            ),
            tooltip: 'Edit Pemeriksaan',
            onPressed: () async {
              final updated = await Navigator.push<Pemeriksaan>(
                context,
                MaterialPageRoute(builder: (_) => FormPage(editData: _data)),
              );
              if (!mounted) return;
              if (updated != null) {
                setState(() => _data = updated);
              }
            },
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: Colors.red.shade600,
            ),
            tooltip: 'Hapus Pemeriksaan',
            onPressed: _konfirmasiHapus,
          ),
        ],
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusBorder, width: 1.5),
              ),
              child: Column(
                children: [
                  Icon(
                    pos
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 54,
                    color: statusColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    pos ? 'POSITIF JENTIK NYAMUK' : 'BEBAS JENTIK (AMAN)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pos
                        ? 'Segera lakukan pengurasan tandon dan penaburan bubuk abate.'
                        : 'Kondisi penampungan air terpantau bersih dan sehat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.green.shade800 : Colors.green.shade200,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'INFORMASI WARGA & PEMANTAUAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: isDark
                          ? Colors.green.shade300
                          : Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    isDark,
                    Icons.person_outline_rounded,
                    'Nama Warga',
                    _data.nama,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.map_outlined,
                    'Wilayah RT',
                    _data.rt,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.family_restroom_outlined,
                    'Kepala Keluarga',
                    _data.kepalaKeluarga,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.groups_outlined,
                    'Anggota Keluarga',
                    _data.anggotaKeluarga.trim().isEmpty
                        ? '-'
                        : _data.anggotaKeluarga,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.badge_outlined,
                    'Kader Pemeriksa',
                    _data.kader,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.water_drop_outlined,
                    'Penampungan Air',
                    '${_data.jumlahDiperiksa} Titik Diperiksa • ${_data.jumlahPositif} Positif Jentik',
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.inventory_2_outlined,
                    'Jenis Penampungan',
                    _data.jenisPenampungan.isEmpty
                        ? '-'
                        : _data.jenisPenampungan.join(', '),
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.medical_services_outlined,
                    'Tindakan',
                    _data.tindakan,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.note_alt_outlined,
                    'Catatan Temuan',
                    (_data.catatan == null || _data.catatan!.isEmpty)
                        ? '-'
                        : _data.catatan!,
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    isDark,
                    Icons.calendar_today_outlined,
                    'Waktu Pemeriksaan',
                    formatTanggalSingkat(_data.tanggal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? Colors.green.shade300
                            : Colors.green.shade800,
                        side: BorderSide(
                          color: Colors.green.shade700,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        final updated = await Navigator.push<Pemeriksaan>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FormPage(editData: _data),
                          ),
                        );
                        if (!mounted) return;
                        if (updated != null) {
                          setState(() => _data = updated);
                        }
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text(
                        'Edit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade600,
                        side: BorderSide(
                          color: Colors.red.shade400,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _konfirmasiHapus,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text(
                  'Kembali ke Dashboard',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    bool isDark,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.green.shade900.withValues(alpha: 0.4)
                : Colors.green.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDark ? Colors.green.shade300 : Colors.green.shade800,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
