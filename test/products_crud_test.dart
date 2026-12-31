import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/screens/admin/product_moderation_screen.dart';
import 'package:tubes_dppb/screens/buyer/catalog_screen.dart';
import 'package:tubes_dppb/screens/seller/product_form_screen.dart';
import 'package:tubes_dppb/screens/seller/seller_products_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

Map<String, dynamic> _sampleProductJson(
  int id, {
  String moderationStatus = 'Approved',
  String? moderationNote,
}) {
  return {
    'id': id,
    'id_seller': 2,
    'category_id': 1,
    'name': 'Produk Preloved #$id',
    'price': 50000 + (id * 1000),
    'stock': 3,
    'condition': 'Like New',
    'availability': 'Available',
    'description': 'Deskripsi barang preloved nomor $id masih sangat bagus.',
    'moderation_status': moderationStatus,
    'moderation_note': moderationNote,
    'seller_name': 'Toko Mahasiswa',
  };
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProductService full CRUD (GET >=20, POST, PUT, PATCH, DELETE)',
      () async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'test-token', role: 'seller', userId: 2);

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer test-token');

      if (request.method == 'GET' && request.url.path.endsWith('/products')) {
        final items = List.generate(20, (i) => _sampleProductJson(i + 1));
        return http.Response(jsonEncode({'data': items}), 200);
      }
      if (request.method == 'POST' && request.url.path.endsWith('/products')) {
        return http.Response(
          jsonEncode({'data': _sampleProductJson(21, moderationStatus: 'Pending')}),
          201,
        );
      }
      if (request.method == 'PUT' && request.url.path.endsWith('/products/21')) {
        return http.Response(
          jsonEncode({'data': _sampleProductJson(21, moderationStatus: 'Pending')}),
          200,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/products/21')) {
        return http.Response(
          jsonEncode({
            'data': _sampleProductJson(
              21,
              moderationStatus: 'Rejected',
              moderationNote: 'Foto kurang jelas',
            ),
          }),
          200,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/products/21')) {
        return http.Response(jsonEncode({'message': 'Deleted'}), 200);
      }

      return http.Response('Not Found', 404);
    });

    final service = ProductService(
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    final catalog = await service.getCatalogProducts();
    expect(catalog.length, 20);

    final created = await service.createProduct(
      Product.fromJson(_sampleProductJson(0)),
    );
    expect(created.id, 21);

    final updated = await service.updateProduct(21, created);
    expect(updated.id, 21);

    expect(
      () => service.moderateProduct(21, status: 'Rejected', moderationNote: ''),
      throwsA(isA<ApiException>()),
    );

    final rejected = await service.moderateProduct(
      21,
      status: 'Rejected',
      moderationNote: 'Foto kurang jelas',
    );
    expect(rejected.moderationStatus, 'Rejected');
    expect(rejected.moderationNote, 'Foto kurang jelas');

    await service.deleteProduct(21);
  });

  testWidgets(
      'CatalogScreen renders GridView.builder (>=20 items) and navigates to ProductDetailScreen',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/products')) {
        final items = List.generate(20, (i) => _sampleProductJson(i + 1));
        return http.Response(jsonEncode({'data': items}), 200);
      }
      return http.Response(jsonEncode({'data': _sampleProductJson(1)}), 200);
    });

    final service = ProductService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: CatalogScreen(productService: service)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Produk Preloved #1'), findsOneWidget);

    await tester.tap(find.text('Produk Preloved #1'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Produk'), findsOneWidget);
    expect(find.text('Toko Mahasiswa'), findsOneWidget);
  });

  testWidgets('SellerProductsScreen displays moderation note and confirms delete',
      (tester) async {
    var deleted = false;
    final mockClient = MockClient((request) async {
      if (request.method == 'DELETE') {
        deleted = true;
        return http.Response('{}', 200);
      }
      return http.Response(
        jsonEncode({
          'data': deleted
              ? <Map<String, dynamic>>[]
              : [
                  _sampleProductJson(
                    10,
                    moderationStatus: 'Rejected',
                    moderationNote: 'Harga tidak sesuai',
                  ),
                ],
        }),
        200,
      );
    });

    final service = ProductService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SellerProductsScreen(productService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Produk Preloved #10'), findsOneWidget);
    expect(find.textContaining('Harga tidak sesuai'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Data'), findsOneWidget);

    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });

  testWidgets('ProductFormScreen validates positive price and non-negative stock',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ProductFormScreen(),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Jaket');
    await tester.enterText(find.byType(TextFormField).at(2), '0');
    await tester.enterText(find.byType(TextFormField).at(3), '-1');

    await tester.ensureVisible(find.text('Publikasikan Produk'));
    await tester.tap(find.text('Publikasikan Produk'));
    await tester.pump();

    expect(find.text('Harga harus > 0'), findsOneWidget);
    expect(find.text('Stok minimal 0'), findsOneWidget);
    expect(find.text('Deskripsi produk wajib diisi'), findsOneWidget);
  });

  testWidgets('ProductModerationScreen approves and requires reason on reject',
      (tester) async {
    String? lastModerationStatus;
    String? lastModerationNote;

    final mockClient = MockClient((request) async {
      if (request.method == 'PATCH') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        lastModerationStatus = body['moderation_status'] as String?;
        lastModerationNote = body['moderation_note'] as String?;
        return http.Response(
          jsonEncode({
            'data': _sampleProductJson(
              5,
              moderationStatus: lastModerationStatus ?? 'Rejected',
              moderationNote: lastModerationNote,
            ),
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': [_sampleProductJson(5, moderationStatus: 'Pending')],
        }),
        200,
      );
    });

    final service = ProductService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: ProductModerationScreen(productService: service)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tolak'));
    await tester.pump();
    expect(find.text('Alasan penolakan wajib diisi'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).last,
      'Foto buram',
    );
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();

    expect(lastModerationStatus, 'Rejected');
    expect(lastModerationNote, 'Foto buram');
  });
}
