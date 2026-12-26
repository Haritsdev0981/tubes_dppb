import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Konfigurasi terpusat untuk REST API TELOVED.
///
/// Secara default mengarah ke server backend lokal (localhost) selama tahap
/// development:
/// - Android Emulator: `http://10.0.2.2:8000/api`
/// - iOS Simulator / Web / Desktop: `http://127.0.0.1:8000/api`
///
/// Base URL dapat dioverride kapan saja (mis. beda port, IP LAN HP fisik,
/// atau URL publik saat sudah di-hosting) menggunakan:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`
class ApiConfig {
  ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// URL dasar REST API aktif.
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  /// Durasi timeout standar untuk setiap request HTTP.
  static const Duration requestTimeout = Duration(seconds: 20);

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/me';

  // 9 Resource CRUD endpoints (3 per anggota)
  static const String products = '/products';
  static const String categories = '/categories';
  static const String productImages = '/product-images';
  static const String users = '/users';
  static const String wishlists = '/wishlists';
  static const String reviews = '/reviews';
  static const String orders = '/orders';
  static const String orderDetails = '/order-details';
  static const String payments = '/payments';

  /// Membangun [Uri] lengkap dari [path] dan [queryParameters] opsional.
  static Uri buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final currentBase = baseUrl;
    final normalizedBase = currentBase.endsWith('/')
        ? currentBase.substring(0, currentBase.length - 1)
        : currentBase;
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final filteredQuery = <String, String>{};
    queryParameters.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        filteredQuery[key] = value.toString();
      }
    });

    return uri.replace(queryParameters: filteredQuery);
  }
}
