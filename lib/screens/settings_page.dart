import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _namaPetugasController = TextEditingController();
  final _wilayahController = TextEditingController();
  bool _temaGelap = false;

  @override
  void initState() {
    super.initState();
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _namaPetugasController.text =
          prefs.getString('namaPetugas') ?? 'Kader Maya';
      _wilayahController.text =
          prefs.getString('wilayah') ?? 'Kel. Dadapsari, Semarang Utara';
      _temaGelap = prefs.getBool('temaGelap') ?? false;
    });
  }

  Future<void> _simpanPengaturan() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = _namaPetugasController.text.trim().isEmpty
        ? 'Kader Maya'
        : _namaPetugasController.text.trim();
    final wilayah = _wilayahController.text.trim().isEmpty
        ? 'Kel. Dadapsari, Semarang Utara'
        : _wilayahController.text.trim();

    await prefs.setString('namaPetugas', nama);
    await prefs.setString('wilayah', wilayah);
    await prefs.setBool('temaGelap', _temaGelap);

    if (!mounted) return;
    JentikApp.of(context)?.setThemeMode(_temaGelap);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Pengaturan berhasil disimpan!'),
        backgroundColor: Colors.green.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _namaPetugasController.dispose();
    _wilayahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18241B) : Colors.white;
    final borderGreen = isDark ? Colors.green.shade800 : Colors.green.shade200;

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
          'Pengaturan Aplikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.green.shade300 : Colors.green.shade900,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderGreen, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROFIL PETUGAS & WILAYAH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: isDark
                          ? Colors.green.shade300
                          : Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nama Petugas / Kader Jumantik',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _namaPetugasController,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.badge_outlined,
                        color: Colors.green.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Wilayah Tugas (RT/RW/Kelurahan)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _wilayahController,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.location_city_outlined,
                        color: Colors.green.shade700,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderGreen, width: 1.2),
              ),
              child: SwitchListTile(
                title: const Text(
                  'Mode Tema Gelap',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
                subtitle: const Text(
                  'Gunakan tampilan gelap yang nyaman di mata',
                  style: TextStyle(fontSize: 12),
                ),
                secondary: Icon(
                  Icons.dark_mode_outlined,
                  color: Colors.green.shade700,
                ),
                value: _temaGelap,
                activeThumbColor: Colors.green.shade600,
                onChanged: (val) {
                  setState(() => _temaGelap = val);
                  JentikApp.of(context)?.setThemeMode(val);
                },
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _simpanPengaturan,
                icon: const Icon(Icons.save_rounded),
                label: const Text(
                  'Simpan Pengaturan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
