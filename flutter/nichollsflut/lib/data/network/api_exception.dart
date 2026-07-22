import 'package:dio/dio.dart';

/// Why a request failed, in terms the UI can act on.
enum ApiErrorKind {
  /// No usable connection, or the host could not be reached.
  network,

  /// The request outlived its timeout.
  timeout,

  /// 401/403 — the session is missing or no longer valid.
  unauthorized,

  /// 404 — the resource does not exist.
  notFound,

  /// 4xx caused by the payload, usually with per-field messages.
  validation,

  /// 5xx — the fault is on the server.
  server,

  /// The caller cancelled the request.
  cancelled,

  /// Anything not covered above.
  unknown,
}

/// The single error type that crosses the repository boundary.
///
/// `DioException` never escapes the data layer: screens match on
/// [ApiErrorKind], so swapping the HTTP client later would not touch the UI.
class ApiException implements Exception {
  final ApiErrorKind kind;

  /// Server-supplied message, if there was one.
  final String? message;

  final int? statusCode;

  /// Field name → error, for form-level display.
  final Map<String, String> fieldErrors;

  const ApiException({
    required this.kind,
    this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  /// True when retrying the same request could plausibly succeed.
  bool get isRetryable =>
      kind == ApiErrorKind.network ||
      kind == ApiErrorKind.timeout ||
      kind == ApiErrorKind.server;

  /// Translates a transport-level failure into a domain-level one.
  factory ApiException.from(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(kind: ApiErrorKind.timeout);
      case DioExceptionType.connectionError:
        return const ApiException(kind: ApiErrorKind.network);
      case DioExceptionType.cancel:
        return const ApiException(kind: ApiErrorKind.cancelled);
      case DioExceptionType.badCertificate:
        return const ApiException(kind: ApiErrorKind.network);
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final response = error.response;
    final status = response?.statusCode;
    if (status == null) {
      return ApiException(
        kind: ApiErrorKind.unknown,
        message: error.message,
      );
    }

    final body = response?.data;
    final payload = body is Map<String, dynamic> ? body : const {};
    final message = payload['message'] as String?;

    final rawErrors = payload['errors'];
    final fieldErrors = <String, String>{
      if (rawErrors is Map)
        for (final entry in rawErrors.entries)
          entry.key.toString(): entry.value is List
              ? (entry.value as List).first.toString()
              : entry.value.toString(),
    };

    final kind = switch (status) {
      401 || 403 => ApiErrorKind.unauthorized,
      404 => ApiErrorKind.notFound,
      >= 400 && < 500 => ApiErrorKind.validation,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };

    return ApiException(
      kind: kind,
      message: message,
      statusCode: status,
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() =>
      'ApiException(${kind.name}${statusCode == null ? '' : ' $statusCode'})'
      '${message == null ? '' : ': $message'}';
}
