import '../../domain/auth/auth_models.dart';
import '../../domain/auth/auth_repository.dart';
import '../dto/auth_dto.dart';
import '../network/api_client.dart';
import '../network/auth_token_store.dart';

/// [AuthRepository] backed by the HTTP API.
///
/// This is the implementation a real deployment uses: enable it with
/// `--dart-define=USE_REMOTE_API=true`. It compiles and is exercised by the
/// tests today, so wiring in a backend later needs no code change here.
class HttpAuthRepository implements AuthRepository {
  static const String _loginPath = '/auth/login';
  static const String _registerPath = '/auth/register';
  static const String _verifyPath = '/auth/verify';
  static const String _resendPath = '/auth/verify/resend';
  static const String _mePath = '/users/me';
  static const String _logoutPath = '/auth/logout';

  final ApiClient _api;
  final AuthTokenStore _tokenStore;

  const HttpAuthRepository({
    required ApiClient api,
    required AuthTokenStore tokenStore,
  })  : _api = api,
        _tokenStore = tokenStore;

  @override
  Future<AuthSession> logIn(Credentials credentials) {
    return guardApiCall(() async {
      final json = await _api.post<Map<String, dynamic>>(
        _loginPath,
        body: {
          'email': credentials.email,
          'password': credentials.password,
        },
      );
      return _persist(AuthSessionDto.fromJson(json).toDomain());
    });
  }

  @override
  Future<AuthSession> register(RegistrationDetails details) {
    return guardApiCall(() async {
      final json = await _api.post<Map<String, dynamic>>(
        _registerPath,
        body: {
          'first_name': details.firstName,
          'last_name': details.lastName,
          'phone': details.phone,
          'email': details.email,
          'password': details.password,
        },
      );
      return _persist(AuthSessionDto.fromJson(json).toDomain());
    });
  }

  @override
  Future<AuthSession> verifyCode({
    required String email,
    required String code,
  }) {
    return guardApiCall(() async {
      final json = await _api.post<Map<String, dynamic>>(
        _verifyPath,
        body: {'email': email, 'code': code},
      );
      return _persist(AuthSessionDto.fromJson(json).toDomain());
    });
  }

  @override
  Future<void> resendCode(String email) {
    return guardApiCall(
      () => _api.post<void>(_resendPath, body: {'email': email}),
    );
  }

  @override
  Future<UserProfile> currentUser() {
    return guardApiCall(() async {
      final json = await _api.get<Map<String, dynamic>>(_mePath);
      return UserDto.fromJson(json).toDomain();
    });
  }

  @override
  Future<void> logOut() async {
    try {
      await guardApiCall(() => _api.post<void>(_logoutPath));
    } finally {
      // The local session is dropped even if the server call fails: the user
      // asked to sign out, and leaving a stale token behind would be worse.
      await _tokenStore.clear();
    }
  }

  /// A session is only useful once its token is available to the interceptor.
  Future<AuthSession> _persist(AuthSession session) async {
    if (session.accessToken.isNotEmpty) {
      await _tokenStore.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
    }
    return session;
  }
}
