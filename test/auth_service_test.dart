import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('login saves token, role, and userId to TokenStorage', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, endsWith('/auth/login'));
      expect(request.headers['Authorization'], isNull);

      return http.Response(
        jsonEncode({
          'token': 'jwt-sample-token',
          'user': {
            'id': 12,
            'name': 'Aurel',
            'email': 'aurel@teloved.test',
            'role': 'Buyer',
          },
        }),
        200,
      );
    });

    final tokenStorage = TokenStorage();
    final authService = AuthService(
      tokenStorage: tokenStorage,
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: tokenStorage),
    );

    final result = await authService.login('aurel@teloved.test', 'secret123');

    expect(result.token, 'jwt-sample-token');
    expect(result.user.role, 'buyer');
    expect(await authService.getToken(), 'jwt-sample-token');
    expect(await authService.getUserRole(), 'buyer');
    expect(await authService.getUserId(), 12);
    expect(await authService.hasValidSession(), isTrue);
  });

  test('register rejects admin role publicly per BR-05', () async {
    final authService = AuthService();

    expect(
      () => authService.register(
        name: 'Admin Test',
        email: 'admin@teloved.test',
        password: 'secret',
        role: 'admin',
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('401 Unauthorized clears session and triggers onUnauthorized', () async {
    var unauthorizedCalled = false;
    final tokenStorage = TokenStorage();
    await tokenStorage.saveSession(
      token: 'expired-token',
      role: 'seller',
      userId: 5,
    );

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer expired-token');
      return http.Response(
        jsonEncode({'message': 'Token kedaluwarsa'}),
        401,
      );
    });

    final authService = AuthService(
      tokenStorage: tokenStorage,
      apiClient: ApiClient(
        httpClient: mockClient,
        tokenStorage: tokenStorage,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    await expectLater(
      authService.getCurrentUser(),
      throwsA(isA<ApiException>()),
    );

    expect(unauthorizedCalled, isTrue);
    expect(await authService.getToken(), isNull);
    expect(await authService.hasValidSession(), isFalse);
  });

  test('logout clears local session even if API call fails', () async {
    final tokenStorage = TokenStorage();
    await tokenStorage.saveSession(
      token: 'active-token',
      role: 'buyer',
      userId: 1,
    );

    final mockClient = MockClient((request) async {
      return http.Response('Server error', 500);
    });

    final authService = AuthService(
      tokenStorage: tokenStorage,
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: tokenStorage),
    );

    await authService.logout();

    expect(await authService.getToken(), isNull);
    expect(await authService.getUserRole(), isNull);
    expect(await authService.hasValidSession(), isFalse);
  });
}
