import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/screens/buyer/product_detail_screen.dart';
import 'package:tubes_dppb/screens/buyer/wishlist_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/product_image_service.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/services/wishlist_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

const _sampleProduct = Product(
  id: 5,
  idSeller: 2,
  categoryId: 1,
  name: 'Sepatu Sneakers Kampus',
  price: 150000,
  stock: 1,
  condition: 'Like New',
  availability: 'Available',
  description: 'Ukuran 41, kondisi mulus.',
  moderationStatus: 'Approved',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('WishlistService full CRUD (GET, POST, PATCH, DELETE + BR-23)',
      () async {
    final storage = TokenStorage();
    await storage.saveSession(token: 'buyer-token', role: 'buyer', userId: 3);

    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer buyer-token');

      if (request.method == 'GET' && request.url.path.endsWith('/wishlists')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 1,
                'user_id': 3,
                'product_id': 5,
                'note': 'Cek minggu depan',
                'product': _sampleProduct.toJson(),
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path.endsWith('/wishlists')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 2,
              'user_id': 3,
              'product_id': 6,
              'note': 'Prioritas utama',
            },
          }),
          201,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/wishlists/2')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 2,
              'user_id': 3,
              'product_id': 6,
              'note': 'Sudah gajian',
            },
          }),
          200,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/wishlists/2')) {
        return http.Response(jsonEncode({'message': 'Deleted'}), 200);
      }

      return http.Response('Not Found', 404);
    });

    final service = WishlistService(
      apiClient: ApiClient(httpClient: mockClient, tokenStorage: storage),
    );

    final list = await service.getWishlists();
    expect(list.length, 1);
    expect(list.first.product?.name, 'Sepatu Sneakers Kampus');

    final added = await service.addToWishlist(
      productId: 6,
      note: 'Prioritas utama',
    );
    expect(added.id, 2);

    final updated = await service.updateWishlistNote(2, note: 'Sudah gajian');
    expect(updated.note, 'Sudah gajian');

    await service.removeFromWishlist(2);
  });

  test('WishlistService propagates duplicate error per BR-23', () async {
    final mockClient = MockClient((request) async {
      if (request.method == 'POST' && request.url.path.endsWith('/wishlists')) {
        return http.Response(
          jsonEncode({'message': 'Produk sudah ada di wishlist Anda.'}),
          409,
        );
      }
      return http.Response('Not Found', 404);
    });

    final service = WishlistService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await expectLater(
      service.addToWishlist(productId: 5),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.message, 'message', contains('sudah ada')),
      ),
    );
  });

  testWidgets('WishlistScreen lists, edits note, and deletes item',
      (tester) async {
    final wishlists = <Map<String, dynamic>>[
      {
        'id': 1,
        'user_id': 3,
        'product_id': 5,
        'note': 'Catatan awal',
        'product': _sampleProduct.toJson(),
      },
    ];

    final mockClient = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode({'data': wishlists}), 200);
      }
      if (request.method == 'PATCH') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        wishlists[0]['note'] = body['note'];
        return http.Response(jsonEncode({'data': wishlists[0]}), 200);
      }
      if (request.method == 'DELETE') {
        wishlists.clear();
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });

    final service = WishlistService(
      apiClient: ApiClient(httpClient: mockClient),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: WishlistScreen(wishlistService: service)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sepatu Sneakers Kampus'), findsOneWidget);
    expect(find.text('Catatan: Catatan awal'), findsOneWidget);

    // Edit catatan wishlist
    await tester.tap(find.text('Catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Catatan baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan: Catatan baru'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(WishlistScreen)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    // Hapus item wishlist dengan ConfirmDialog
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(find.text('Wishlist masih kosong'), findsOneWidget);
  });

  testWidgets('ProductDetailScreen toggles wishlist via WishlistService',
      (tester) async {
    final mockClient = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/wishlists')) {
        return http.Response(jsonEncode({'data': <Map<String, dynamic>>[]}), 200);
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/product-images')) {
        return http.Response(jsonEncode({'data': <Map<String, dynamic>>[]}), 200);
      }
      if (request.method == 'POST' && request.url.path.endsWith('/wishlists')) {
        return http.Response(
          jsonEncode({
            'data': {'id': 9, 'user_id': 3, 'product_id': 5},
          }),
          201,
        );
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith('/wishlists/9')) {
        return http.Response('{}', 200);
      }
      return http.Response('{}', 200);
    });

    final apiClient = ApiClient(httpClient: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProductDetailScreen(
          product: _sampleProduct,
          productImageService: ProductImageService(apiClient: apiClient),
          wishlistService: WishlistService(apiClient: apiClient),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(
      find.text('"Sepatu Sneakers Kampus" ditambahkan ke Wishlist.'),
      findsOneWidget,
    );

    ScaffoldMessenger.of(tester.element(find.byType(ProductDetailScreen)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(
      find.text('"Sepatu Sneakers Kampus" dihapus dari Wishlist.'),
      findsOneWidget,
    );
  });
}
