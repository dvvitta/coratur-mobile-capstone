class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.role = 'user',
  });

  final String id;
  final String name;
  final String email;
  final String? avatar;
  final String role;

  /// Hanya akun pembelajar (`user`) yang diizinkan memakai aplikasi mobile.
  bool get isLearner => role == 'user';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] as String?)?.trim().toLowerCase();
    return AuthUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Arka',
      email: json['email'] as String? ?? '',
      avatar: json['avatar'] as String?,
      role: (rawRole != null && rawRole.isNotEmpty) ? rawRole : 'user',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    if (avatar != null) 'avatar': avatar,
    'role': role,
  };
}
