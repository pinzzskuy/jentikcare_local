export 'database/database_helper.dart';
export 'database/pemeriksaan_repository.dart';
export 'models/pemeriksaan.dart';
export 'models/warga_master.dart';
export 'screens/dashboard_page.dart';
export 'screens/detail_page.dart';
export 'screens/form_page.dart';
export 'screens/login_page.dart';
export 'screens/rekap_rt_page.dart';
export 'screens/screen_utils.dart';
export 'screens/settings_page.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/dashboard_page.dart';
import 'screens/form_page.dart';
import 'screens/login_page.dart';
import 'screens/rekap_rt_page.dart';
import 'screens/settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('temaGelap') ?? false;
  runApp(JentikApp(initialDarkMode: isDark));
}

class JentikApp extends StatefulWidget {
  final bool initialDarkMode;
  const JentikApp({super.key, this.initialDarkMode = false});

  static JentikAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<JentikAppState>();

  @override
  State<JentikApp> createState() => JentikAppState();
}

class JentikAppState extends State<JentikApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  void setThemeMode(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JentikCare Local',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FAF8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
          primary: Colors.green.shade700,
          surface: Colors.white,
          onPrimary: Colors.white,
          onSurface: const Color(0xFF1B2E1E),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101812),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
          primary: Colors.green.shade500,
          surface: const Color(0xFF18241B),
          onPrimary: Colors.white,
          onSurface: const Color(0xFFE8F3EA),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/form': (context) => const FormPage(),
        '/settings': (context) => const SettingsPage(),
        '/rekap': (context) => const RekapRtPage(),
      },
    );
  }
}
