import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/screens/admin/admin_shell.dart';
import 'package:tubes_dppb/screens/buyer/buyer_shell.dart';
import 'package:tubes_dppb/screens/seller/seller_shell.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BuyerShell navigates across all 4 tabs without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const BuyerShell(
          catalogTab: Center(child: Text('Katalog Tab')),
          wishlistTab: Center(child: Text('Wishlist Tab')),
          profileTab: Center(child: Text('Profil Buyer Tab')),
        ),
      ),
    );

    expect(find.text('Beranda TELOVED'), findsOneWidget);
    expect(find.text('Katalog Tab'), findsOneWidget);

    await tester.tap(find.text('Wishlist').last);
    await tester.pumpAndSettle();
    expect(find.text('Wishlist Saya'), findsOneWidget);
    expect(find.text('Wishlist Tab'), findsOneWidget);

    await tester.tap(find.text('Pesanan').last);
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Saya').first, findsOneWidget);

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.text('Profil Buyer').first, findsOneWidget);
  });

  testWidgets('SellerShell renders dashboard and navigates all 4 tabs',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360); // Landscape test
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SellerShell(
          productsTab: Center(child: Text('Produk Seller Tab')),
          profileTab: Center(child: Text('Profil Seller Tab')),
        ),
      ),
    );

    expect(find.text('Dashboard Seller'), findsOneWidget);
    expect(find.text('Ringkasan Produk & Penjualan'), findsOneWidget);

    await tester.tap(find.text('Produk').last);
    await tester.pumpAndSettle();
    expect(find.text('Produk Saya').first, findsOneWidget);
    expect(find.text('Produk Seller Tab'), findsOneWidget);

    await tester.tap(find.text('Pesanan').last);
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Masuk').first, findsOneWidget);

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.text('Profil Seller').first, findsOneWidget);
  });

  testWidgets('AdminShell renders dashboard and navigates all 4 tabs',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AdminShell(
          moderationTab: Center(child: Text('Moderasi Tab')),
          categoriesTab: Center(child: Text('Kategori Tab')),
          usersTab: Center(child: Text('Pengguna Tab')),
        ),
      ),
    );

    expect(find.text('Dashboard Admin'), findsOneWidget);
    expect(find.text('Ringkasan Sistem'), findsOneWidget);

    await tester.tap(find.text('Moderasi').last);
    await tester.pumpAndSettle();
    expect(find.text('Moderasi Produk').first, findsOneWidget);
    expect(find.text('Moderasi Tab'), findsOneWidget);

    await tester.tap(find.text('Kategori').last);
    await tester.pumpAndSettle();
    expect(find.text('Kelola Kategori').first, findsOneWidget);

    await tester.tap(find.text('Pengguna').last);
    await tester.pumpAndSettle();
    expect(find.text('Kelola Pengguna'), findsOneWidget);
  });

  testWidgets(
      'Shell logout shows ConfirmDialog, clears token, and redirects to login',
      (tester) async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'active-token', role: 'buyer', userId: 7);

    final mockClient = MockClient((_) async => http.Response('{}', 200));
    final authService = AuthService(
      tokenStorage: storage,
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BuyerShell(
          authService: authService,
          catalogTab: const Center(child: Text('Katalog Tab')),
          wishlistTab: const Center(child: Text('Wishlist Tab')),
          profileTab: const Center(child: Text('Profil Buyer Tab')),
        ),
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('Halaman Login')),
        },
      ),
    );

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar Akun'), findsOneWidget);

    await tester.tap(find.text('Logout').last);
    await tester.pumpAndSettle();

    expect(find.text('Halaman Login'), findsOneWidget);
    expect(await storage.getToken(), isNull);
  });
}
