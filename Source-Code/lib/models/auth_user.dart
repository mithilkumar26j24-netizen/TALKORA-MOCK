enum AuthProviderType {
  email('Email'),
  google('Google'),
  guest('Guest');

  const AuthProviderType(this.label);

  final String label;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.provider,
    required this.signedInAt,
  });

  final String id;
  final String name;
  final String email;
  final AuthProviderType provider;
  final DateTime signedInAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'provider': provider.name,
        'signedInAt': signedInAt.toIso8601String(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final providerName = json['provider'] as String?;
    final provider = AuthProviderType.values.firstWhere(
      (p) => p.name == providerName,
      orElse: () => AuthProviderType.email,
    );
    return AuthUser(
      id: json['id'] as String? ?? 'user',
      name: json['name'] as String? ?? 'Learner',
      email: json['email'] as String? ?? '',
      provider: provider,
      signedInAt: DateTime.tryParse(json['signedInAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AuthResult {
  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
  });

  const AuthResult.ok(AuthUser user) : this._(success: true, user: user);

  const AuthResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final AuthUser? user;
  final String? errorMessage;
}
