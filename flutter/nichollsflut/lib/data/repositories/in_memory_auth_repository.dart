import '../../domain/auth/auth_models.dart';
import '../../domain/auth/auth_repository.dart';
import '../network/api_exception.dart';
import '../network/auth_token_store.dart';

/// [AuthRepository] that runs entirely on the device.
///
/// This is what the app uses while there is no backend. It deliberately mimics
/// a real server — latency, validation errors, a verification code — so the UI
/// exercises its loading and error states instead of always taking the happy
/// path.
class InMemoryAuthRepository implements AuthRepository {
  /// The code the verify screen accepts.
  static const String verificationCode = '123456';

  static const Duration _latency = Duration(milliseconds: 700);

  final AuthTokenStore _tokenStore;

  UserProfile? _user;

  InMemoryAuthRepository({required AuthTokenStore tokenStore})
      : _tokenStore = tokenStore;

  @override
  Future<AuthSession> logIn(Credentials credentials) async {
    await Future<void>.delayed(_latency);

    final fieldErrors = <String, String>{
      if (!_looksLikeEmail(credentials.email)) 'email': 'invalidEmail',
      if (credentials.password.length < 6) 'password': 'passwordTooShort',
    };
    if (fieldErrors.isNotEmpty) {
      throw ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 422,
        fieldErrors: fieldErrors,
      );
    }

    final user = UserProfile(
      id: 'local-user',
      fullName: _nameFromEmail(credentials.email),
      email: credentials.email,
      phone: '+57 305 423 7099',
    );
    _user = user;
    return _issue(user);
  }

  @override
  Future<AuthSession> register(RegistrationDetails details) async {
    await Future<void>.delayed(_latency);

    final user = UserProfile(
      id: 'local-user',
      fullName: '${details.firstName} ${details.lastName}'.trim(),
      email: details.email,
      phone: details.phone,
    );
    _user = user;

    // Registration stops short of a token: the account is not usable until the
    // emailed code is confirmed.
    return AuthSession(
      user: user,
      accessToken: '',
      requiresVerification: true,
    );
  }

  @override
  Future<AuthSession> verifyCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(_latency);

    if (code != verificationCode) {
      throw const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 422,
        fieldErrors: {'code': 'invalidCode'},
      );
    }

    final user = _user ??
        UserProfile(
          id: 'local-user',
          fullName: _nameFromEmail(email),
          email: email,
          phone: '+57 305 423 7099',
        );
    _user = user;
    return _issue(user);
  }

  @override
  Future<void> resendCode(String email) async {
    await Future<void>.delayed(_latency);
  }

  @override
  Future<UserProfile> currentUser() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final user = _user;
    if (user == null) {
      throw const ApiException(kind: ApiErrorKind.unauthorized, statusCode: 401);
    }
    return user;
  }

  @override
  Future<void> logOut() async {
    _user = null;
    await _tokenStore.clear();
  }

  Future<AuthSession> _issue(UserProfile user) async {
    const token = 'local-session-token';
    await _tokenStore.save(accessToken: token);
    return AuthSession(user: user, accessToken: token);
  }

  static bool _looksLikeEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
    return local
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
