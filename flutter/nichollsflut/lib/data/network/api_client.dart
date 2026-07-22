import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import 'api_exception.dart';
import 'auth_token_store.dart';

/// The app's single HTTP entry point.
///
/// Cross-cutting concerns — auth headers, correlation ids, logging, retries and
/// error translation — are configured once here as interceptors. Repositories
/// only describe endpoints and decode payloads.
class ApiClient {
  final Dio _dio;
  final AuthTokenStore _tokenStore;

  ApiClient({required AuthTokenStore tokenStore, Dio? dio})
      : _tokenStore = tokenStore,
        _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      // Non-2xx is handled by the error interceptor rather than by every
      // call site checking a status code.
      validateStatus: (status) => status != null && status >= 200 && status < 300,
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_tokenStore),
      _RetryInterceptor(_dio),
      if (kDebugMode && AppConfig.verboseHttpLogs) _LogInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  /// Exposed so tests can install a mock adapter.
  @visibleForTesting
  Dio get raw => _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<T>(
      path,
      queryParameters: query,
      cancelToken: cancelToken,
    );
    return response.data as T;
  }

  Future<T> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.post<T>(
      path,
      data: body,
      queryParameters: query,
      cancelToken: cancelToken,
    );
    return response.data as T;
  }

  Future<T> put<T>(
    String path, {
    Object? body,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.put<T>(
      path,
      data: body,
      cancelToken: cancelToken,
    );
    return response.data as T;
  }

  Future<void> delete(String path, {CancelToken? cancelToken}) async {
    await _dio.delete<void>(path, cancelToken: cancelToken);
  }
}

/// Attaches the bearer token and a per-request id used to correlate client
/// reports with server logs.
class _AuthInterceptor extends Interceptor {
  final AuthTokenStore _tokenStore;
  int _requestCounter = 0;

  _AuthInterceptor(this._tokenStore);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStore.accessToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['X-Request-Id'] =
        '${DateTime.now().microsecondsSinceEpoch}-${_requestCounter++}';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A rejected token is dead weight: dropping it flips `isAuthenticated`,
    // which is what sends the user back to the login screen.
    final status = err.response?.statusCode;
    if (status == 401) {
      unawaited(_tokenStore.clear());
    }
    handler.next(err);
  }
}

/// Retries transient failures with exponential backoff and jitter.
///
/// Only idempotent verbs are retried — replaying a POST could create the same
/// resource twice.
class _RetryInterceptor extends Interceptor {
  static const Set<String> _idempotentMethods = {'GET', 'HEAD', 'PUT', 'DELETE'};

  final Dio _dio;
  final math.Random _random = math.Random();

  _RetryInterceptor(this._dio);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra['retry_attempt'] as int?) ?? 0;

    if (!_shouldRetry(err) || attempt >= AppConfig.maxRetries) {
      return handler.next(err);
    }

    final backoff = AppConfig.retryBackoff * math.pow(2, attempt).toDouble();
    final jitter = Duration(milliseconds: _random.nextInt(120));
    await Future<void>.delayed(backoff + jitter);

    options.extra['retry_attempt'] = attempt + 1;
    try {
      final response = await _dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException err) {
    if (!_idempotentMethods.contains(err.requestOptions.method.toUpperCase())) {
      return false;
    }
    return ApiException.from(err).isRetryable;
  }
}

/// Debug-only request tracing. Authorization headers are never printed.
class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    debugPrint(
      '← ${response.statusCode} ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '✗ ${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.uri}',
    );
    handler.next(err);
  }
}

/// Converts every transport failure into an [ApiException] so nothing below
/// this line has to know that Dio exists.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ApiException.from(err),
      ),
    );
  }
}

/// Unwraps the [ApiException] that `_ErrorInterceptor` attached.
///
/// Repositories wrap their calls in this so callers only ever catch
/// [ApiException].
Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (error) {
    final wrapped = error.error;
    throw wrapped is ApiException ? wrapped : ApiException.from(error);
  }
}
