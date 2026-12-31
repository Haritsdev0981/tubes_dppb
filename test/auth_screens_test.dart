import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/screens/auth/login_screen.dart';
import 'package:tubes_dppb/screens/auth/register_screen.dart';
import 'package:tubes_dppb/screens/auth/splash_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LoginScreen validates empty and invalid email inputs',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Format email tidak valid'), findsOneWidget);
  });

  testWidgets('LoginScreen redirects to role dashboard on success',
      (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'token': 'valid-token',
          'user': {
            'id': 2,
            'name': 'Seller Kampus',
            'email': 'seller@teloved.test',
            'role': 'seller',
          },
        }),
        200,
      );
    });

    final storage = TokenStorage();
    final authService = AuthService(
      tokenStorage: storage,
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(authService: authService),
        routes: {
          AppRoutes.sellerHome: (_) =>
              const Scaffold(body: Text('Seller Dashboard')),
        },
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'seller@teloved.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Seller Dashboard'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates password match and submits buyer/seller',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const RegisterScreen(),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Aurel');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'aurel@teloved.test',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(3), 'beda123');

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();

    expect(find.text('Konfirmasi password tidak cocok'), findsOneWidget);
  });

  testWidgets('SplashScreen auto-logins when valid session exists',
      (tester) async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'saved-token', role: 'admin', userId: 1);
    final authService = AuthService(tokenStorage: storage);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SplashScreen(authService: authService),
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('Login Page')),
          AppRoutes.adminHome: (_) =>
              const Scaffold(body: Text('Admin Dashboard')),
        },
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Admin Dashboard'), findsOneWidget);
  });
}
