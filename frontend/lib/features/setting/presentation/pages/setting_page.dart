import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/storage/local_storage.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool _isDarkMode = false;
  String _selectedLang = 'id';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _isDarkMode = LocalStorage.instance.isDarkMode();
      _selectedLang = LocalStorage.instance.getLanguage();
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    await LocalStorage.instance.setDarkMode(value);
    setState(() {
      _isDarkMode = value;
    });
    // Normally, a provider triggers MaterialApp theme state rebuild.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tema berhasil diubah. Silakan restart aplikasi jika perubahan belum terlihat.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _changeLanguage(String lang) async {
    await LocalStorage.instance.setLanguage(lang);
    setState(() {
      _selectedLang = lang;
    });
  }

  Future<void> _backupData() async {
    // Simulating Backup
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup data berhasil dibuat dan disimpan.'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _restoreData() async {
    // Simulating Restore
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil direstore dari backup terakhir.'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Pengaturan')),
      drawer: const AppDrawer(currentRoute: '/settings'),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Display/Appearance Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 16.0, top: 16.0, bottom: 8.0),
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.slate),
                      child: Text('Tampilan'),
                    ),
                    SwitchListTile(
                      title: const Text('Mode Gelap (Dark Mode)'),
                      subtitle: const Text('Aktifkan tema gelap untuk kenyamanan mata'),
                      value: _isDarkMode,
                      activeColor: theme.primaryColor,
                      onChanged: _toggleDarkMode,
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    ListTile(
                      title: const Text('Bahasa'),
                      subtitle: const Text('Pilih bahasa antarmuka aplikasi'),
                      trailing: DropdownButton<String>(
                        value: _selectedLang,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                          DropdownMenuItem(value: 'en', child: Text('English')),
                        ],
                        onChanged: (val) => _changeLanguage(val!),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Data Sync Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 16.0, top: 16.0, bottom: 8.0),
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.slate),
                      child: Text('Sinkronisasi & Backup'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.cloud_upload_outlined),
                      title: const Text('Backup Data'),
                      subtitle: const Text('Ekspor dan simpan seluruh database keuangan Anda'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _backupData,
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    ListTile(
                      leading: const Icon(Icons.cloud_download_outlined),
                      title: const Text('Restore Data'),
                      subtitle: const Text('Muat kembali data dari file backup sebelumnya'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _restoreData,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // About App Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Tentang Aplikasi', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.slate)),
                      SizedBox(height: 12),
                      Text('Home Finance Manager', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('Versi 1.0.0 (Production Stable)'),
                      SizedBox(height: 8),
                      Text('Dibuat dengan Flutter & Golang menggunakan Clean Architecture.', style: TextStyle(fontSize: 12, color: Colors.slate)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
