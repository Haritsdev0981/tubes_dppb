import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/dashboard_summary_card.dart';

/// Shell navigasi utama untuk POV **Admin** dengan 4 tab `BottomNavigationBar`:
/// 1. Dashboard Admin (ringkasan total pengguna, produk, antrean moderasi)
/// 2. Moderasi Produk (`products`)
/// 3. Kelola Kategori (`categories`)
/// 4. Kelola Pengguna & Profil (`users`)
class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    this.initialIndex = 0,
    this.authService,
    this.dashboardTab,
    this.moderationTab,
    this.categoriesTab,
    this.usersTab,
  });

  final int initialIndex;
  final AuthService? authService;
  final Widget? dashboardTab;
  final Widget? moderationTab;
  final Widget? categoriesTab;
  final Widget? usersTab;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  static const List<String> _titles = [
    'Dashboard Admin',
    'Moderasi Produk',
    'Kelola Kategori',
    'Kelola Pengguna',
  ];

  late int _currentIndex;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _titles.length - 1);
    _authService = widget.authService ?? AuthService();
  }

  void _selectTab(int index) {
    if (index == _currentIndex) {
      return;
    }
    setState(() => _currentIndex = index);
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmDialog.showLogout(context);
    if (!confirmed || !mounted) {
      return;
    }

    await _authService.logout();
    if (!mounted) {
      return;
    }

    AppSnackbar.showInfo(context, 'Anda telah keluar dari akun Admin.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      widget.dashboardTab ?? _AdminDashboardOverview(onSelectTab: _selectTab),
      widget.moderationTab ??
          const RoleTabPlaceholder(
            icon: Icons.fact_check_outlined,
            title: 'Moderasi Produk',
            description:
                'Tinjau antrean produk baru, setujui publikasi (Approve), tolak dengan alasan (Reject), atau nonaktifkan produk melanggar.',
            issueRef: 'Integrasi CRUD #7 (products - moderasi)',
          ),
      widget.categoriesTab ??
          const RoleTabPlaceholder(
            icon: Icons.category_outlined,
            title: 'Kelola Kategori',
            description:
                'Tambah, ubah, dan hapus kategori produk preloved TELOVED (validasi nama unik & relasi produk).',
            issueRef: 'Integrasi CRUD #8 (categories)',
          ),
      widget.usersTab ??
          RoleTabPlaceholder(
            icon: Icons.manage_accounts_outlined,
            title: 'Kelola Pengguna & Profil',
            description:
                'Verifikasi akun mahasiswa, blokir/aktifkan pengguna, kelola akun, atau keluar dari sesi Admin.',
            issueRef: 'Integrasi CRUD #10 (users)',
            actionLabel: 'Logout',
            onAction: _handleLogout,
          ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        onTap: _selectTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings_outlined),
            activeIcon: Icon(Icons.admin_panel_settings_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            activeIcon: Icon(Icons.fact_check_rounded),
            label: 'Moderasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category_rounded),
            label: 'Kategori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts_outlined),
            activeIcon: Icon(Icons.manage_accounts_rounded),
            label: 'Pengguna',
          ),
        ],
      ),
    );
  }
}

class _AdminDashboardOverview extends StatelessWidget {
  const _AdminDashboardOverview({required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: AppTheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Panel Kontrol Admin TELOVED',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Pantau pengguna, antrean moderasi produk, dan manajemen kategori marketplace.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Ringkasan Sistem',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ResponsiveMetricGrid(
            children: [
              DashboardSummaryCard(
                title: 'Total Pengguna',
                value: '0',
                subtitle: 'Buyer, Seller & Admin',
                icon: Icons.people_outline_rounded,
                accentColor: AppTheme.primary,
                onTap: () => onSelectTab(3),
              ),
              DashboardSummaryCard(
                title: 'Total Produk',
                value: '0',
                subtitle: 'Produk terdaftar di katalog',
                icon: Icons.inventory_2_outlined,
                accentColor: AppTheme.info,
                onTap: () => onSelectTab(1),
              ),
              DashboardSummaryCard(
                title: 'Antrean Moderasi',
                value: '0',
                subtitle: 'Perlu Approve / Reject',
                icon: Icons.pending_actions_rounded,
                accentColor: AppTheme.warning,
                onTap: () => onSelectTab(1),
              ),
              DashboardSummaryCard(
                title: 'Total Kategori',
                value: '0',
                subtitle: 'Kategori aktif marketplace',
                icon: Icons.category_outlined,
                accentColor: AppTheme.success,
                onTap: () => onSelectTab(2),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Aksi Cepat Admin',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => onSelectTab(1),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Buka Antrean Moderasi'),
              ),
              OutlinedButton.icon(
                onPressed: () => onSelectTab(2),
                icon: const Icon(Icons.category_outlined),
                label: const Text('Kelola Kategori'),
              ),
              OutlinedButton.icon(
                onPressed: () => onSelectTab(3),
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('Kelola Pengguna'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
