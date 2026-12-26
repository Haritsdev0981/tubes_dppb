import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan sesi autentikasi lokal (Bearer Token, User ID, dan Role).
///
/// Token selalu diambil dari respons login API dan tidak pernah di-hardcode.
class TokenStorage {
  static const String _tokenKey = 'teloved_auth_token';
  static const String _roleKey = 'teloved_user_role';
  static const String _userIdKey = 'teloved_user_id';

  Future<void> saveSession({
    required String token,
    required String role,
    int? userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_roleKey, role.toLowerCase());
    if (userId != null) {
      await prefs.setInt(_userIdKey, userId);
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  Future<bool> hasValidSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_userIdKey);
  }
}
