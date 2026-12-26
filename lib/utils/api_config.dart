/// Konfigurasi terpusat untuk REST API publik TELOVED.
///
/// Base URL dapat dioverride saat build/run menggunakan:
/// `flutter run --dart-define=API_BASE_URL=https://api.domain-kelompok.com/api`
class ApiConfig {
  ApiConfig._();

  /// URL publik REST API yang sudah di-hosting (bukan localhost/10.0.2.2/IP lokal).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.teloved.example.com/api',
  );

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
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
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
