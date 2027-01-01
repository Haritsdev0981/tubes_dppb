/// Model data pengguna TELOVED sesuai PRD Bab 13 & Issue #10.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.address,
    this.nim,
    this.verificationStatus = 'Unverified',
    this.isActive = true,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;

  /// Role pengguna: `buyer`, `seller`, atau `admin`.
  final String role;

  final String? phone;
  final String? address;
  final String? nim;

  /// Status verifikasi mahasiswa: `Unverified`, `Pending`, `Verified`, atau `Rejected`.
  final String verificationStatus;

  final bool isActive;
  final DateTime? createdAt;

  static const List<String> allowedRoles = ['buyer', 'seller', 'admin'];
  static const List<String> allowedVerificationStatuses = [
    'Unverified',
    'Pending',
    'Verified',
    'Rejected',
  ];

  bool get isVerified => verificationStatus.trim().toLowerCase() == 'verified';
  bool get canRequestVerification {
    final normalizedRole = role.trim().toLowerCase();
    final normalizedStatus = verificationStatus.trim().toLowerCase();
    return (normalizedRole == 'buyer' || normalizedRole == 'seller') &&
        (normalizedStatus == 'unverified' || normalizedStatus == 'rejected');
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['user_id'] ?? 0;
    final parsedId = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    return User(
      id: parsedId,
      name: (json['name'] ?? '').toString().trim(),
      email: (json['email'] ?? '').toString().trim(),
      role: (json['role'] ?? 'buyer').toString().trim().toLowerCase(),
      phone: json['phone']?.toString().trim(),
      address: json['address']?.toString().trim(),
      nim: json['nim']?.toString().trim(),
      verificationStatus: _normalizeVerificationStatus(
        (json['verification_status'] ??
                (json['is_verified'] == true || json['is_verified'] == 1
                    ? 'Verified'
                    : 'Unverified'))
            .toString(),
      ),
      isActive: json['is_active'] == null
          ? true
          : (json['is_active'] == true ||
              json['is_active'] == 1 ||
              json['is_active']?.toString().toLowerCase() == 'true'),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      'name': name.trim(),
      'email': email.trim(),
      'role': role.trim().toLowerCase(),
      if (phone != null && phone!.trim().isNotEmpty) 'phone': phone!.trim(),
      if (address != null && address!.trim().isNotEmpty)
        'address': address!.trim(),
      if (nim != null && nim!.trim().isNotEmpty) 'nim': nim!.trim(),
      'verification_status': verificationStatus,
      'is_active': isActive,
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? phone,
    String? address,
    String? nim,
    String? verificationStatus,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      nim: nim ?? this.nim,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String _normalizeVerificationStatus(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'verified':
        return 'Verified';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      case 'unverified':
      default:
        return 'Unverified';
    }
  }
}
