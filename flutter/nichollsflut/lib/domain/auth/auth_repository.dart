import 'auth_models.dart';

/// The authentication contract the UI programs against.
///
/// Screens depend on this interface only. Whether the answer comes from an HTTP
/// backend or from the in-memory implementation is decided once, in the service
/// locator, and is invisible from here up.
///
/// Every method throws `ApiException` on failure.
abstract interface class AuthRepository {
  /// Exchanges credentials for a session and persists the token.
  Future<AuthSession> logIn(Credentials credentials);

  /// Creates an account. The returned session is normally marked
  /// [AuthSession.requiresVerification].
  Future<AuthSession> register(RegistrationDetails details);

  /// Confirms the emailed code for [email].
  Future<AuthSession> verifyCode({required String email, required String code});

  /// Asks the backend to send a fresh verification code.
  Future<void> resendCode(String email);

  /// Fetches the current user.
  Future<UserProfile> currentUser();

  /// Drops the local session.
  Future<void> logOut();
}
