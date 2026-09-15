/// The authenticated user returned by the login API.
class AuthUser {
  const AuthUser({required this.email, required this.name});

  final String email;
  final String name;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        email: json['email'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}

/// Parsed `/auth/verifyUser` response. [raw] keeps the complete payload so the
/// full response can be persisted verbatim.
class AuthSession {
  const AuthSession({
    required this.status,
    required this.message,
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.raw,
  });

  final bool status;
  final String message;
  final AuthUser user;
  final String accessToken;
  final String refreshToken;
  final Map<String, dynamic> raw;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        status: json['status'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        user: AuthUser.fromJson(
          (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        accessToken: json['accessToken'] as String? ?? '',
        refreshToken: json['refreshToken'] as String? ?? '',
        raw: json,
      );
}
