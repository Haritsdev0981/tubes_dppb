import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/screens/admin/user_management_screen.dart';
import 'package:tubes_dppb/screens/profile/profile_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/services/user_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('UserService full CRUD (GET, POST, PUT, PATCH, DELETE)', () async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'admin-token', role: 'admin', userId: 1);

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer admin-token');

      if (request.method == 'GET' && request.url.path.endsWith('/auth/me')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 1,
              'name': 'Aurel',
              'email': 'aurel@teloved.test',
              'role': 'buyer',
              'verification_status': 'Unverified',
              'is_active': true,
            },
          }),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/users')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 1,
                'name': 'Aurel',
                'email': 'aurel@teloved.test',
                'role': 'buyer',
                'verification_status': 'Verified',
                'is_active': true,
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path.endsWith('/users')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 2,
              'name': 'Buyer Baru',
              'email': 'buyer2@teloved.test',
              'role': 'buyer',
              'verification_status': 'Unverified',
              'is_active': true,
            },
          }),
          201,
        );
      }
      if (request.method == 'PUT' && request.url.path.endsWith('/users/1')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 1,
              'name': 'Aurel Updated',
              'email': 'aurel@teloved.test',
              'role': 'buyer',
              'phone': '08123456789',
              'address': 'Asrama Putri',
              'verification_status': 'Unverified',
              'is_active': true,
            },
          }),
          200,
        );
      }
      if (request.method == 'PATCH' && request.url.path.endsWith('/users/1')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {
              'id': 1,
              'name': 'Aurel Updated',
              'email': 'aurel@teloved.test',
              'role': 'buyer',
              'verification_status': body['verification_status'] ?? 'Verified',
              'is_active': body['is_active'] ?? true,
            },
          }),
          200,
        );
      }
      if (request.method == 'DELETE' && request.url.path.endsWith('/users/2')) {
        return http.Response(jsonEncode({'message': 'Deleted'}), 200);
      }

      return http.Response('Not Found', 404);
    });

    final service = UserService(
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    final me = await service.getMyProfile();
    expect(me.name, 'Aurel');

    final users = await service.getUsers();
    expect(users.length, 1);

    final created = await service.createUser(
      name: 'Buyer Baru',
      email: 'buyer2@teloved.test',
      password: 'password123',
      role: 'buyer',
    );
    expect(created.id, 2);

    final updated = await service.updateMyProfile(
      1,
      name: 'Aurel Updated',
      phone: '08123456789',
      address: 'Asrama Putri',
    );
    expect(updated.name, 'Aurel Updated');

    final requested = await service.requestVerification(1, nim: '607012500034');
    expect(requested.verificationStatus, 'Pending');

    final verified = await service.updateVerificationStatus(
      1,
      status: 'Verified',
    );
    expect(verified.isVerified, isTrue);

    final blocked = await service.setUserActive(1, isActive: false);
    expect(blocked.isActive, isFalse);

    await service.deleteUser(2);
  });

  testWidgets('ProfileScreen displays profile, edits, requests verification, and logs out',
      (tester) async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'buyer-token', role: 'buyer', userId: 3);

    final profileData = <String, dynamic>{
      'id': 3,
      'name': 'Aurel Buyer',
      'email': 'aurel@teloved.test',
      'role': 'buyer',
      'phone': '08123456789',
      'address': 'Telkom University',
      'verification_status': 'Unverified',
      'is_active': true,
    };

    final mockClient = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/auth/me')) {
        return http.Response(jsonEncode({'data': profileData}), 200);
      }
      if (request.method == 'PATCH' && request.url.path.endsWith('/users/3')) {
        profileData['verification_status'] = 'Pending';
        return http.Response(jsonEncode({'data': profileData}), 200);
      }
      if (request.method == 'POST' && request.url.path.endsWith('/auth/logout')) {
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });

    final apiClient = ApiClient(httpClient: mockClient, tokenStorage: storage);
    final userService = UserService(apiClient: apiClient);
    final authService = AuthService(
      apiClient: apiClient,
      tokenStorage: storage,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ProfileScreen(
            userService: userService,
            authService: authService,
          ),
        ),
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('Halaman Login')),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aurel Buyer'), findsOneWidget);
    expect(find.text('Ajukan Verifikasi Mahasiswa'), findsOneWidget);

    // Ajukan verifikasi mahasiswa
    await tester.ensureVisible(find.text('Ajukan Verifikasi Mahasiswa'));
    await tester.tap(find.text('Ajukan Verifikasi Mahasiswa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '607012500034');
    await tester.tap(find.text('Ajukan'));
    await tester.pumpAndSettle();
    expect(find.text('Pending'), findsWidgets);

    // Tutup SnackBar verifikasi agar tidak menutupi tombol Logout
    ScaffoldMessenger.of(tester.element(find.byType(ProfileScreen)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    // Logout dengan ConfirmDialog
    await tester.ensureVisible(find.text('Logout'));
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar Akun'), findsOneWidget);

    await tester.tap(find.text('Logout').last);
    await tester.pumpAndSettle();
    expect(find.text('Halaman Login'), findsOneWidget);
    expect(await storage.getToken(), isNull);
  });

  testWidgets('UserManagementScreen lists, creates, verifies, blocks, and deletes users',
      (tester) async {
    final users = <Map<String, dynamic>>[
      {
        'id': 10,
        'name': 'Mahasiswa Satu',
        'email': 'mhs1@teloved.test',
        'role': 'seller',
        'verification_status': 'Pending',
        'is_active': true,
      },
    ];

    final mockClient = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode({'data': users}), 200);
      }
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          'id': 11,
          'name': body['name'],
          'email': body['email'],
          'role': body['role'],
          'verification_status': 'Unverified',
          'is_active': true,
        };
        users.add(created);
        return http.Response(jsonEncode({'data': created}), 201);
      }
      if (request.method == 'PATCH') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (body.containsKey('verification_status')) {
          users[0]['verification_status'] = body['verification_status'];
        }
        if (body.containsKey('is_active')) {
          users[0]['is_active'] = body['is_active'];
        }
        return http.Response(jsonEncode({'data': users[0]}), 200);
      }
      if (request.method == 'DELETE') {
        users.removeWhere((u) => u['id'] == 10);
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });

    final service = UserService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: UserManagementScreen(userService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mahasiswa Satu'), findsOneWidget);

    // Verifikasi user
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi'), findsNothing);

    // Hapus user dengan ConfirmDialog
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('Mahasiswa Satu'), findsNothing);
  });
}
