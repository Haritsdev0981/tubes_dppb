import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/screens/auth/login_screen.dart';
import 'package:tubes_dppb/screens/auth/register_screen.dart';
import 'package:tubes_dppb/screens/auth/splash_screen.dart';
import 'package:tubes_dppb/screens/auth/welcome_screen.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  runApp(const TelovedApp());
}

/// Titik masuk utama aplikasi TELOVED.
///
/// Sesuai ketentuan modularitas DPPB, file ini hanya memuat `runApp`,
/// konfigurasi `MaterialApp`, tema dasar, dan registrasi routes.
class TelovedApp extends StatelessWidget {
  const TelovedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TELOVED',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.welcome: (context) => const WelcomeScreen(),
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        // Placeholder sementara sebelum BuyerShell, SellerShell, AdminShell (#6) di-merge.
        AppRoutes.buyerHome: (context) => const _RolePlaceholder(role: 'Buyer'),
        AppRoutes.sellerHome: (context) =>
            const _RolePlaceholder(role: 'Seller'),
        AppRoutes.adminHome: (context) => const _RolePlaceholder(role: 'Admin'),
      },
    );
  }
}

class _RolePlaceholder extends StatelessWidget {
  const _RolePlaceholder({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard $role')),
      body: Center(
        child: Text('Halaman $role Shell'),
      ),
    );
  }
}
