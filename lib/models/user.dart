/// Represents an application user with role-based permissions and admin verification.
/// Supported roles:
/// - admin: Full control over users, verification badges, listings, bookings, and ads.
/// - owner: Can publish, edit, delete, and promote their own property listings.
/// - tenant: Can browse, search, save favorites, message owners, and request bookings.
class User {
  final int id;
  final String email;
  final String password;
  final String name;
  final String role;
  final String? phone;
  final String? avatarUrl;
  final bool isVerified;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.name,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.isVerified = false,
    this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    DateTime? parsedCreated;
    final rawCreated = map['createdAt'] ?? map['created_at'];
    if (rawCreated is String && rawCreated.isNotEmpty) {
      parsedCreated = DateTime.tryParse(rawCreated);
    }

    return User(
      id: (map['id'] as num?)?.toInt() ?? 0,
      email: map['email']?.toString() ?? '',
      password: map['password']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      role: _normalizeRole(map['role']?.toString() ?? 'tenant'),
      phone: map['phone']?.toString(),
      avatarUrl: map['avatarUrl']?.toString() ?? map['avatar_url']?.toString(),
      isVerified: map['isVerified'] == true || map['isVerified'] == 1 || map['is_verified'] == 1,
      createdAt: parsedCreated,
    );
  }

  /// Normalizes Arabic or English role strings into canonical keys.
  static String _normalizeRole(String raw) {
    final lower = raw.toLowerCase().trim();
    if (lower == 'admin' || raw == 'مدير' || raw == 'أدمن') return 'admin';
    if (lower == 'owner' || raw == 'صاحب عقار') return 'owner';
    return 'tenant';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'name': name,
      'role': role,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'is_verified': isVerified ? 1 : 0,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? email,
    String? password,
    String? name,
    String? role,
    String? phone,
    String? avatarUrl,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isOwner => role == 'owner';
  bool get isTenant => role == 'tenant';

  /// Strictly enforced per requirements: only property owners can publish listings.
  bool get canCreateListing => isOwner;

  String get roleDisplayName {
    if (isAdmin) return 'مدير التطبيق (أدمن)';
    if (isOwner) return 'صاحب عقار';
    return 'مستأجر / باحث عن سكن';
  }
}
