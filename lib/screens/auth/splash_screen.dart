import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/screens/auth/login_screen.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

/// Halaman awal untuk pengecekan sesi Auto-Login berdasarkan token lokal.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAutoLogin();
    });
  }

  Future<void> _checkAutoLogin() async {
    final hasSession = await _authService.hasValidSession();
    final role = hasSession ? await _authService.getUserRole() : null;

    if (!mounted) {
      return;
    }

    if (hasSession && role != null && role.isNotEmpty) {
      Navigator.of(context).pushReplacementNamed(routeForRole(role));
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  size: 72,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'TELOVED',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Campus-Based Preloved Marketplace',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 28),
                const CircularProgressIndicator(color: AppTheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
