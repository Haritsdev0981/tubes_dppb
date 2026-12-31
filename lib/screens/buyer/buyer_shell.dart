import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/dashboard_summary_card.dart';

/// Shell navigasi utama untuk POV **Buyer** dengan 4 tab `BottomNavigationBar`:
/// 1. Beranda / Katalog (`products`)
/// 2. Wishlist (`wishlists`)
/// 3. Pesanan Saya (`orders`)
/// 4. Profil Buyer (`users`)
class BuyerShell extends StatefulWidget {
  const BuyerShell({
    super.key,
    this.initialIndex = 0,
    this.authService,
    this.catalogTab,
    this.wishlistTab,
    this.ordersTab,
    this.profileTab,
  });

  final int initialIndex;
  final AuthService? authService;
  final Widget? catalogTab;
  final Widget? wishlistTab;
  final Widget? ordersTab;
  final Widget? profileTab;

  @override
  State<BuyerShell> createState() => _BuyerShellState();
}

class _BuyerShellState extends State<BuyerShell> {
  static const List<String> _titles = [
    'Beranda TELOVED',
    'Wishlist Saya',
    'Pesanan Saya',
    'Profil Buyer',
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

    AppSnackbar.showInfo(context, 'Anda telah keluar dari akun Buyer.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      widget.catalogTab ?? _BuyerHomeOverview(onSelectTab: _selectTab),
      widget.wishlistTab ??
          const RoleTabPlaceholder(
            icon: Icons.favorite_outline_rounded,
            title: 'Wishlist Buyer',
            description:
                'Daftar produk preloved favorit Anda akan ditampilkan menggunakan ListView.builder.',
            issueRef: 'Integrasi CRUD #11 (wishlists)',
          ),
      widget.ordersTab ??
          const RoleTabPlaceholder(
            icon: Icons.receipt_long_outlined,
            title: 'Pesanan Saya',
            description:
                'Riwayat pesanan, status pengiriman, konfirmasi penerimaan, dan pembayaran tampil di sini.',
            issueRef: 'Integrasi CRUD #13–#15 (orders & payments)',
          ),
      widget.profileTab ??
          RoleTabPlaceholder(
            icon: Icons.person_outline_rounded,
            title: 'Profil Buyer',
            description:
                'Kelola data profil, ajukan verifikasi mahasiswa Telkom University, atau keluar dari akun.',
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
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Wishlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _BuyerHomeOverview extends StatelessWidget {
  const _BuyerHomeOverview({required this.onSelectTab});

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
                    Icons.shopping_bag_outlined,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang, Buyer!',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Temukan barang preloved berkualitas dari mahasiswa Telkom University.',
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
            'Ringkasan Aktivitas Buyer',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ResponsiveMetricGrid(
            children: [
              DashboardSummaryCard(
                title: 'Katalog Produk',
                value: 'GridView',
                subtitle: 'Min. 20 produk dari API (#7)',
                icon: Icons.grid_view_rounded,
                accentColor: AppTheme.primary,
                onTap: () => AppSnackbar.showInfo(
                  context,
                  'Katalog produk akan terhubung pada Issue #7.',
                ),
              ),
              DashboardSummaryCard(
                title: 'Wishlist',
                value: '0 Item',
                subtitle: 'Barang yang disimpan (#11)',
                icon: Icons.favorite_rounded,
                accentColor: AppTheme.secondary,
                onTap: () => onSelectTab(1),
              ),
              DashboardSummaryCard(
                title: 'Pesanan Aktif',
                value: '0 Order',
                subtitle: 'Pantau status transaksi (#13)',
                icon: Icons.local_shipping_outlined,
                accentColor: AppTheme.info,
                onTap: () => onSelectTab(2),
              ),
              DashboardSummaryCard(
                title: 'Profil & Verifikasi',
                value: 'Buyer',
                subtitle: 'Kelola akun mahasiswa (#10)',
                icon: Icons.verified_user_outlined,
                accentColor: AppTheme.success,
                onTap: () => onSelectTab(3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
