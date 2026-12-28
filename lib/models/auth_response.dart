/// Representasi data pengguna terautentikasi dari respons REST API TELOVED.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isVerified = false,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isVerified;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['user_id'] ?? 0;
    final parsedId = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return AuthUser(
      id: parsedId,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'buyer').toString().trim().toLowerCase(),
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'is_verified': isVerified,
    };
  }
}

/// Model respons autentikasi (Login/Register) dari REST API TELOVED.
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
    this.message,
  });

  final String token;
  final AuthUser user;
  final String? message;

  bool get hasToken => token.isNotEmpty;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawToken =
        payload['token'] ?? payload['access_token'] ?? json['token'] ?? '';
    final userJson = payload['user'] is Map<String, dynamic>
        ? payload['user'] as Map<String, dynamic>
        : payload;

    return AuthResponse(
      token: rawToken.toString().trim(),
      user: AuthUser.fromJson(userJson),
      message: (json['message'] ?? payload['message'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user': user.toJson(),
      if (message != null) 'message': message,
    };
  }
}
