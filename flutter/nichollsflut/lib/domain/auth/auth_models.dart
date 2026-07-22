import 'package:flutter/foundation.dart';

/// What the user types on the login screen.
@immutable
class Credentials {
  final String email;
  final String password;

  const Credentials({required this.email, required this.password});
}

/// What the user types on the register screen.
@immutable
class RegistrationDetails {
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String password;

  const RegistrationDetails({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.password,
  });
}

/// The signed-in user, as the UI needs them.
@immutable
class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;

  /// Remote avatar, if the account has one. Locally picked photos live in
  /// `UserAvatarState` until they are uploaded.
  final String? avatarUrl;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });
}

/// A successful authentication: who the user is plus how to prove it.
@immutable
class AuthSession {
  final UserProfile user;
  final String accessToken;
  final String? refreshToken;

  /// True when the account still needs the emailed code confirmed.
  final bool requiresVerification;

  const AuthSession({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    this.requiresVerification = false,
  });
}
