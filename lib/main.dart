import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/screens/auth/welcome_screen.dart';
import 'package:tubes_dppb/utils/app_routes.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.welcome,
      routes: {
        AppRoutes.welcome: (context) => const WelcomeScreen(),
      },
    );
  }
}
