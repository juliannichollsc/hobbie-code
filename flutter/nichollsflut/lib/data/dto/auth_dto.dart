import '../../domain/auth/auth_models.dart';

/// Wire format for a user, kept separate from [UserProfile] so a change in the
/// backend's JSON shape never reaches the widgets.
class UserDto {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? avatarUrl;

  const UserDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id']?.toString() ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
      };

  UserProfile toDomain() {
    return UserProfile(
      id: id,
      fullName: '$firstName $lastName'.trim(),
      email: email,
      phone: phone,
      avatarUrl: avatarUrl,
    );
  }
}

/// Wire format for a successful authentication.
class AuthSessionDto {
  final UserDto user;
  final String accessToken;
  final String? refreshToken;
  final bool requiresVerification;

  const AuthSessionDto({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    this.requiresVerification = false,
  });

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    return AuthSessionDto(
      user: UserDto.fromJson(json['user'] as Map<String, dynamic>? ?? const {}),
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String?,
      requiresVerification: json['requires_verification'] as bool? ?? false,
    );
  }

  AuthSession toDomain() {
    return AuthSession(
      user: user.toDomain(),
      accessToken: accessToken,
      refreshToken: refreshToken,
      requiresVerification: requiresVerification,
    );
  }
}
