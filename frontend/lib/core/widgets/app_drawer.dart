import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:family_kas/core/storage/secure_storage.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.currentRoute});

  final String currentRoute;

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        title: const Text('Log Out'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await SecureStorage.instance.clearTokens();
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero, // Solid flat UI design
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: theme.primaryColor,
              shape: BoxShape.rectangle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'FamilyKas',
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Keuangan Keluarga',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  context: context,
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                  title: 'Dashboard',
                  route: '/',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.account_balance_wallet_outlined,
                  activeIcon: Icons.account_balance_wallet,
                  title: 'Pemasukan',
                  route: '/incomes',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.shopping_bag_outlined,
                  activeIcon: Icons.shopping_bag,
                  title: 'Pengeluaran',
                  route: '/expenses',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.category_outlined,
                  activeIcon: Icons.category,
                  title: 'Kategori',
                  route: '/categories',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.pie_chart_outline,
                  activeIcon: Icons.pie_chart,
                  title: 'Budget Bulanan',
                  route: '/budgets',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.track_changes_outlined,
                  activeIcon: Icons.track_changes,
                  title: 'Target Tabungan',
                  route: '/savings',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.assessment_outlined,
                  activeIcon: Icons.assessment,
                  title: 'Laporan Keuangan',
                  route: '/reports',
                ),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                _buildMenuItem(
                  context: context,
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  title: 'Profil Saya',
                  route: '/profile',
                ),
                _buildMenuItem(
                  context: context,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  title: 'Pengaturan',
                  route: '/settings',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(color: theme.colorScheme.error, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Log Out'),
                  onPressed: () => _logout(context),
                ),
                const SizedBox(height: 12),
                Text(
                  'Versi 1.0.0+4',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required String route,
  }) {
    final isActive = currentRoute == route;
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        isActive ? activeIcon : icon,
        color: isActive ? theme.primaryColor : Colors.blueGrey.shade600,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          color: isActive ? theme.primaryColor : Colors.blueGrey.shade800,
        ),
      ),
      selected: isActive,
      selectedTileColor: theme.primaryColor.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
      ),
      onTap: () {
        if (!isActive) {
          context.go(route);
        } else {
          Navigator.pop(context); // Close drawer
        }
      },
    );
  }
}
