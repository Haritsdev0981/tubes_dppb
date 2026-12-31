import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/screens/buyer/product_detail_screen.dart';
import 'package:tubes_dppb/screens/seller/product_images_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/product_image_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

const _sampleProduct = Product(
  id: 7,
  idSeller: 2,
  categoryId: 1,
  name: 'Kamera Mirrorless Preloved',
  price: 2500000,
  stock: 1,
  condition: 'Like New',
  availability: 'Available',
  description: 'Lengkap dengan dus dan charger.',
  moderationStatus: 'Approved',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProductImageService full CRUD (GET, POST, PATCH, DELETE)', () async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'seller-token', role: 'seller', userId: 2);

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer seller-token');

      if (request.method == 'GET' &&
          request.url.path.endsWith('/product-images')) {
        expect(request.url.queryParameters['product_id'], '7');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 1,
                'product_id': 7,
                'image_url': 'https://example.com/2.jpg',
                'is_primary': false,
                'sort_order': 2,
              },
              {
                'id': 2,
                'product_id': 7,
                'image_url': 'https://example.com/1.jpg',
                'is_primary': true,
                'sort_order': 1,
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/product-images')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 3,
              'product_id': 7,
              'image_url': 'https://example.com/3.jpg',
              'is_primary': false,
              'sort_order': 3,
            },
          }),
          201,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/product-images/3')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 3,
              'product_id': 7,
              'image_url': 'https://example.com/3.jpg',
              'is_primary': true,
              'sort_order': 1,
            },
          }),
          200,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/product-images/3')) {
        return http.Response(jsonEncode({'message': 'Deleted'}), 200);
      }

      return http.Response('Not Found', 404);
    });

    final service = ProductImageService(
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    final list = await service.getProductImages(7);
    expect(list.length, 2);
    // Primary photo harus muncul pertama
    expect(list.first.isPrimary, isTrue);

    final created = await service.createProductImage(
      productId: 7,
      imageUrl: 'https://example.com/3.jpg',
      sortOrder: 3,
    );
    expect(created.id, 3);

    final updated = await service.updateProductImage(
      3,
      isPrimary: true,
      sortOrder: 1,
    );
    expect(updated.isPrimary, isTrue);

    await service.deleteProductImage(3);
  });

  testWidgets('ProductImagesScreen adds, sets primary, and deletes product photo',
      (tester) async {
    final images = <Map<String, dynamic>>[
      {
        'id': 1,
        'product_id': 7,
        'image_url': 'https://example.com/a.jpg',
        'is_primary': false,
        'sort_order': 1,
      },
    ];

    final mockClient = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode({'data': images}), 200);
      }
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          'id': 2,
          'product_id': 7,
          'image_url': body['image_url'],
          'is_primary': body['is_primary'],
          'sort_order': body['sort_order'],
        };
        images.add(created);
        return http.Response(jsonEncode({'data': created}), 201);
      }
      if (request.method == 'PATCH') {
        images[0]['is_primary'] = true;
        return http.Response(jsonEncode({'data': images[0]}), 200);
      }
      if (request.method == 'DELETE') {
        images.removeWhere((item) => item['id'] == 1);
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });

    final service = ProductImageService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProductImagesScreen(
          product: _sampleProduct,
          productImageService: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('https://example.com/a.jpg'), findsOneWidget);

    // Tambah foto baru
    await tester.tap(find.text('Tambah Foto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'https://example.com/b.jpg',
    );
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/b.jpg'), findsOneWidget);

    // Set foto utama
    await tester.tap(find.text('Jadikan Utama').first);
    await tester.pumpAndSettle();
    expect(find.text('Foto Utama'), findsOneWidget);

    // Hapus foto dengan ConfirmDialog
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    expect(find.text('Hapus Data'), findsOneWidget);
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/a.jpg'), findsNothing);
  });

  testWidgets('ProductDetailScreen renders PageView gallery with multiple images',
      (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 1,
              'product_id': 7,
              'image_url': 'https://example.com/front.jpg',
              'is_primary': true,
              'sort_order': 1,
            },
            {
              'id': 2,
              'product_id': 7,
              'image_url': 'https://example.com/back.jpg',
              'is_primary': false,
              'sort_order': 2,
            },
            {
              'id': 3,
              'product_id': 7,
              'image_url': 'https://example.com/detail.jpg',
              'is_primary': false,
              'sort_order': 3,
            },
          ],
        }),
        200,
      );
    });

    final imageService = ProductImageService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProductDetailScreen(
          product: _sampleProduct,
          productImageService: imageService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
  });
}
