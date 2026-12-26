/// Konstanta named routes aplikasi TELOVED untuk 3 POV (Buyer, Seller, Admin).
class AppRoutes {
  AppRoutes._();

  static const String welcome = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';

  // Shell navigasi per role
  static const String buyerHome = '/buyer';
  static const String sellerHome = '/seller';
  static const String adminHome = '/admin';
}
