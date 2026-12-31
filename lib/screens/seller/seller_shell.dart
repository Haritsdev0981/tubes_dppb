import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/dashboard_summary_card.dart';

/// Shell navigasi utama untuk POV **Seller** dengan 4 tab `BottomNavigationBar`:
/// 1. Dashboard Seller (ringkasan jumlah produk & status penjualan)
/// 2. Produk Saya (`products` & `product_images`)
/// 3. Pesanan Masuk (`orders` & `payments`)
/// 4. Profil Seller (`users`)
class SellerShell extends StatefulWidget {
  const SellerShell({
    super.key,
    this.initialIndex = 0,
    this.authService,
    this.dashboardTab,
    this.productsTab,
    this.ordersTab,
    this.profileTab,
  });

  final int initialIndex;
  final AuthService? authService;
  final Widget? dashboardTab;
  final Widget? productsTab;
  final Widget? ordersTab;
  final Widget? profileTab;

  @override
  State<SellerShell> createState() => _SellerShellState();
}

class _SellerShellState extends State<SellerShell> {
  static const List<String> _titles = [
    'Dashboard Seller',
    'Produk Saya',
    'Pesanan Masuk',
    'Profil Seller',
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

    AppSnackbar.showInfo(context, 'Anda telah keluar dari akun Seller.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      widget.dashboardTab ?? _SellerDashboardOverview(onSelectTab: _selectTab),
      widget.productsTab ??
          const RoleTabPlaceholder(
            icon: Icons.inventory_2_outlined,
            title: 'Produk Saya',
            description:
                'Kelola daftar produk preloved, stok, harga, status moderasi, serta galeri foto produk.',
            issueRef: 'Integrasi CRUD #7 (products) & #9 (product_images)',
          ),
      widget.ordersTab ??
          const RoleTabPlaceholder(
            icon: Icons.assignment_outlined,
            title: 'Pesanan Masuk',
            description:
                'Pantau status pembayaran pesanan masuk dan perbarui status pengiriman (Processing → Shipped → Delivered).',
            issueRef: 'Integrasi CRUD #13 (orders) & #15 (payments)',
          ),
      widget.profileTab ??
          RoleTabPlaceholder(
            icon: Icons.store_mall_directory_outlined,
            title: 'Profil Seller',
            description:
                'Kelola profil toko/penjual, ajukan verifikasi mahasiswa, atau keluar dari akun.',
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
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2_rounded),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment_rounded),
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

class _SellerDashboardOverview extends StatelessWidget {
  const _SellerDashboardOverview({required this.onSelectTab});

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
                    Icons.store_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ringkasan Toko Seller',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Kelola produk preloved, pantau moderasi, dan proses pesanan masuk dengan mudah.',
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
            'Ringkasan Produk & Penjualan',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ResponsiveMetricGrid(
            children: [
              DashboardSummaryCard(
                title: 'Total Produk',
                value: '0',
                subtitle: 'Produk aktif & terjual',
                icon: Icons.inventory_2_rounded,
                accentColor: AppTheme.primary,
                onTap: () => onSelectTab(1),
              ),
              DashboardSummaryCard(
                title: 'Menunggu Moderasi',
                value: '0',
                subtitle: 'Status review Admin',
                icon: Icons.hourglass_top_rounded,
                accentColor: AppTheme.warning,
                onTap: () => onSelectTab(1),
              ),
              DashboardSummaryCard(
                title: 'Pesanan Masuk',
                value: '0',
                subtitle: 'Siap diproses (Paid)',
                icon: Icons.shopping_cart_checkout_rounded,
                accentColor: AppTheme.info,
                onTap: () => onSelectTab(2),
              ),
              DashboardSummaryCard(
                title: 'Transaksi Selesai',
                value: '0',
                subtitle: 'Status Completed',
                icon: Icons.check_circle_outline_rounded,
                accentColor: AppTheme.success,
                onTap: () => onSelectTab(2),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Aksi Cepat',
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
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Kelola Produk'),
              ),
              OutlinedButton.icon(
                onPressed: () => onSelectTab(2),
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('Lihat Pesanan Masuk'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
