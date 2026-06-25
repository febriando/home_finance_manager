import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:home_finance_manager/features/authentication/presentation/providers/auth_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  final _formKeyProfile = GlobalKey<FormState>();
  final _formKeyPassword = GlobalKey<FormState>();

  bool _isSavingProfile = false;
  bool _isSavingPassword = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _nameController.text = user.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (_formKeyProfile.currentState!.validate()) {
      setState(() => _isSavingProfile = true);
      try {
        final response = await ApiClient.instance.dio.put(
          ApiEndpoints.profile,
          data: {'name': _nameController.text},
        );

        if (response.statusCode == 200 && response.data['success'] == true && mounted) {
          ref.read(authProvider.notifier).checkAuthStatus(); // Refresh provider state
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui.'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        // Error
      } finally {
        setState(() => _isSavingProfile = false);
      }
    }
  }

  Future<void> _changePassword() async {
    if (_formKeyPassword.currentState!.validate()) {
      setState(() => _isSavingPassword = true);
      try {
        final response = await ApiClient.instance.dio.put(
          ApiEndpoints.password,
          data: {
            'old_password': _oldPasswordController.text,
            'new_password': _newPasswordController.text,
          },
        );

        if (response.statusCode == 200 && response.data['success'] == true && mounted) {
          _oldPasswordController.clear();
          _newPasswordController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kata sandi berhasil diubah.'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kata sandi lama salah.'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isSavingPassword = false);
      }
    }
  }

  Future<void> _uploadAvatar() async {
    // Simple simulated upload or standard file selection wrapper.
    // In production Flutter, we use package image_picker and post MultipartFile.
    // For this build, we mock the photo upload process or trigger a mock call.
    try {
      final formData = FormData.fromMap({
        'avatar': MultipartFile.fromString('mock_binary_data', filename: 'avatar.png'),
      });

      final response = await ApiClient.instance.dio.post(
        ApiEndpoints.avatar,
        data: formData,
      );

      if (response.statusCode == 200 && response.data['success'] == true && mounted) {
        ref.read(authProvider.notifier).checkAuthStatus(); // Refresh state
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diperbarui.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      // Error
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);
    final user = authState.user;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Loading user data...')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Profil')),
      drawer: const AppDrawer(currentRoute: '/profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar Panel
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: theme.primaryColor.withOpacity(0.1),
                              backgroundImage: user.profilePicture != null
                                  ? NetworkImage('${ApiEndpoints.host}${user.profilePicture}')
                                  : null,
                              child: user.profilePicture == null
                                  ? Icon(Icons.person, size: 50, color: theme.primaryColor)
                                  : null,
                            ),
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: theme.primaryColor,
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                onPressed: _uploadAvatar,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(user.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(user.email, style: const TextStyle(color: Colors.blueGrey)),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(user.role.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Edit Profile Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKeyProfile,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Detail Profil', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(color: Color(0xFFE2E8F0), height: 24),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                            validator: (val) => val == null || val.isEmpty ? 'Nama tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isSavingProfile ? null : _updateProfile,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: _isSavingProfile ? const CircularProgressIndicator() : const Text('UPDATE PROFIL'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Change Password Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKeyPassword,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Ubah Kata Sandi', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(color: Color(0xFFE2E8F0), height: 24),
                          TextFormField(
                            controller: _oldPasswordController,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Kata Sandi Lama'),
                            validator: (val) => val == null || val.isEmpty ? 'Kata sandi lama wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _newPasswordController,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Kata sandi baru wajib diisi';
                              if (val.length < 6) return 'Minimal 6 karakter';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isSavingPassword ? null : _changePassword,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: _isSavingPassword ? const CircularProgressIndicator() : const Text('UBAH KATA SANDI'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
