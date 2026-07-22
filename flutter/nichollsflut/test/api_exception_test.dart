import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nichollsflut/data/network/api_exception.dart';

DioException responseError(int status, {Object? body}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

DioException transportError(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/test'),
    type: type,
  );
}

void main() {
  group('ApiException.from', () {
    test('maps transport failures to their own kinds', () {
      expect(
        ApiException.from(transportError(DioExceptionType.connectionError)).kind,
        ApiErrorKind.network,
      );
      expect(
        ApiException.from(
          transportError(DioExceptionType.connectionTimeout),
        ).kind,
        ApiErrorKind.timeout,
      );
      expect(
        ApiException.from(transportError(DioExceptionType.cancel)).kind,
        ApiErrorKind.cancelled,
      );
    });

    test('maps status codes to their kinds', () {
      expect(ApiException.from(responseError(401)).kind,
          ApiErrorKind.unauthorized);
      expect(ApiException.from(responseError(403)).kind,
          ApiErrorKind.unauthorized);
      expect(ApiException.from(responseError(404)).kind, ApiErrorKind.notFound);
      expect(
        ApiException.from(responseError(422)).kind,
        ApiErrorKind.validation,
      );
      expect(ApiException.from(responseError(500)).kind, ApiErrorKind.server);
    });

    test('extracts the server message and per-field errors', () {
      final error = ApiException.from(
        responseError(422, body: {
          'message': 'Validation failed',
          'errors': {
            'email': ['invalidEmail'],
            'password': 'passwordTooShort',
          },
        }),
      );

      expect(error.message, 'Validation failed');
      expect(error.statusCode, 422);
      // A list of messages and a bare string are both accepted; the first
      // message wins either way.
      expect(error.fieldErrors['email'], 'invalidEmail');
      expect(error.fieldErrors['password'], 'passwordTooShort');
    });

    test('survives a body that is not the expected shape', () {
      final error = ApiException.from(responseError(500, body: 'plain text'));

      expect(error.kind, ApiErrorKind.server);
      expect(error.message, isNull);
      expect(error.fieldErrors, isEmpty);
    });
  });

  group('isRetryable', () {
    test('is true only for failures that could resolve themselves', () {
      expect(
        const ApiException(kind: ApiErrorKind.network).isRetryable,
        isTrue,
      );
      expect(
        const ApiException(kind: ApiErrorKind.timeout).isRetryable,
        isTrue,
      );
      expect(const ApiException(kind: ApiErrorKind.server).isRetryable, isTrue);

      // Retrying these would fail identically every time.
      expect(
        const ApiException(kind: ApiErrorKind.validation).isRetryable,
        isFalse,
      );
      expect(
        const ApiException(kind: ApiErrorKind.unauthorized).isRetryable,
        isFalse,
      );
      expect(
        const ApiException(kind: ApiErrorKind.notFound).isRetryable,
        isFalse,
      );
    });
  });
}
