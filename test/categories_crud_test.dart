import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/screens/admin/category_management_screen.dart';
import 'package:tubes_dppb/screens/buyer/catalog_screen.dart';
import 'package:tubes_dppb/screens/seller/product_form_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/category_service.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CategoryService full CRUD (GET, POST, PUT, DELETE + BR-19 error)',
      () async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'admin-token', role: 'admin', userId: 1);

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer admin-token');

      if (request.method == 'GET' && request.url.path.endsWith('/categories')) {
        return http.Response(
          jsonEncode({
            'data': [
              {'id': 1, 'name': 'Elektronik', 'description': 'Gadget kampus'},
              {'id': 2, 'name': 'Buku', 'description': 'Buku kuliah'},
            ],
          }),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/categories/1')) {
        return http.Response(
          jsonEncode({
            'data': {'id': 1, 'name': 'Elektronik', 'description': 'Gadget'},
          }),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path.endsWith('/categories')) {
        return http.Response(
          jsonEncode({
            'data': {'id': 3, 'name': 'Pakaian', 'description': 'Outfit'},
          }),
          201,
        );
      }
      if (request.method == 'PUT' &&
          request.url.path.endsWith('/categories/3')) {
        return http.Response(
          jsonEncode({
            'data': {'id': 3, 'name': 'Fashion', 'description': 'Updated'},
          }),
          200,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/categories/1')) {
        return http.Response(
          jsonEncode({
            'message': 'Kategori masih digunakan oleh produk aktif.',
          }),
          409,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/categories/3')) {
        return http.Response(jsonEncode({'message': 'Deleted'}), 200);
      }

      return http.Response('Not Found', 404);
    });

    final service = CategoryService(
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    final list = await service.getCategories();
    expect(list.length, 2);

    final detail = await service.getCategoryDetail(1);
    expect(detail.name, 'Elektronik');

    final created = await service.createCategory(
      name: 'Pakaian',
      description: 'Outfit',
    );
    expect(created.id, 3);

    final updated = await service.updateCategory(
      3,
      name: 'Fashion',
      description: 'Updated',
    );
    expect(updated.name, 'Fashion');

    await expectLater(
      service.deleteCategory(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('masih digunakan'),
        ),
      ),
    );

    await service.deleteCategory(3);
  });

  testWidgets(
      'CategoryManagementScreen creates, validates duplicate, and handles BR-19 delete error',
      (tester) async {
    final categories = <Map<String, dynamic>>[
      {'id': 1, 'name': 'Elektronik', 'description': 'Laptop & Aksesoris'},
    ];

    final mockClient = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode({'data': categories}), 200);
      }
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          'id': 2,
          'name': body['name'],
          'description': body['description'],
        };
        categories.add(created);
        return http.Response(jsonEncode({'data': created}), 201);
      }
      if (request.method == 'DELETE') {
        return http.Response(
          jsonEncode({'message': 'Kategori masih dipakai produk.'}),
          409,
        );
      }
      return http.Response('{}', 200);
    });

    final service = CategoryService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: CategoryManagementScreen(categoryService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Elektronik'), findsOneWidget);

    // Tambah kategori dengan nama duplikat -> harus ditolak validator
    await tester.tap(find.text('Tambah Kategori'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'elektronik');
    await tester.tap(find.text('Tambah'));
    await tester.pump();
    expect(find.text('Nama kategori sudah digunakan'), findsOneWidget);

    // Tambah kategori baru valid
    await tester.enterText(find.byType(TextFormField).first, 'Buku Kuliah');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Buku Kuliah'), findsOneWidget);

    // Hapus kategori -> API tolak karena BR-19 -> SnackBar tampil
    await tester.tap(find.byTooltip('Hapus kategori').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori masih dipakai produk.'), findsOneWidget);
  });

  testWidgets('CatalogScreen displays category filter chips and filters API',
      (tester) async {
    String? requestedCategoryId;

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/categories')) {
        return http.Response(
          jsonEncode({
            'data': [
              {'id': 1, 'name': 'Elektronik'},
              {'id': 2, 'name': 'Buku'},
            ],
          }),
          200,
        );
      }
      requestedCategoryId = request.url.queryParameters['category_id'];
      return http.Response(jsonEncode({'data': <Map<String, dynamic>>[]}), 200);
    });

    final apiClient = ApiClient(httpClient: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CatalogScreen(
            productService: ProductService(apiClient: apiClient),
            categoryService: CategoryService(apiClient: apiClient),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semua Kategori'), findsOneWidget);
    expect(find.text('Elektronik'), findsOneWidget);
    expect(find.text('Buku'), findsOneWidget);

    await tester.tap(find.text('Buku'));
    await tester.pumpAndSettle();

    expect(requestedCategoryId, '2');
  });

  testWidgets('ProductFormScreen renders category dropdown from CategoryService',
      (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': [
            {'id': 1, 'name': 'Elektronik'},
            {'id': 2, 'name': 'Pakaian'},
          ],
        }),
        200,
      );
    });

    final categoryService = CategoryService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProductFormScreen(categoryService: categoryService),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kategori Produk'), findsOneWidget);
    expect(find.text('Elektronik'), findsOneWidget);
  });
}
