import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = appThemeMode.value == ThemeMode.dark;

  Future<void> _changeTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    appThemeMode.value = value ? ThemeMode.dark : ThemeMode.light;
    setState(() => _darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode gelap'),
              subtitle: const Text('Ubah tampilan aplikasi menjadi gelap atau terang.'),
              value: _darkMode,
              onChanged: _changeTheme,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Tentang TargetBelajar'),
              subtitle: Text(
                'Aplikasi sederhana untuk membantu mengelola target belajar, memantau progres, dan membangun kebiasaan belajar.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
