import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/screens/admin/admin_shell.dart';
import 'package:tubes_dppb/screens/auth/login_screen.dart';
import 'package:tubes_dppb/screens/auth/register_screen.dart';
import 'package:tubes_dppb/screens/auth/splash_screen.dart';
import 'package:tubes_dppb/screens/auth/welcome_screen.dart';
import 'package:tubes_dppb/screens/buyer/buyer_shell.dart';
import 'package:tubes_dppb/screens/seller/seller_shell.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  runApp(const TelovedApp());
}

/// Titik masuk utama aplikasi TELOVED.
///
/// Sesuai ketentuan modularitas DPPB, file ini hanya memuat `runApp`,
/// konfigurasi `MaterialApp`, tema dasar, dan registrasi routes 3 POV.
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
        AppRoutes.buyerHome: (context) => const BuyerShell(),
        AppRoutes.sellerHome: (context) => const SellerShell(),
        AppRoutes.adminHome: (context) => const AdminShell(),
      },
    );
  }
}
