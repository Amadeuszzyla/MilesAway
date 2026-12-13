import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/network/api_exception.dart';

void main() {
  group('ApiException.fromDio', () {
    final statusCases = <int, ApiErrorType>{
      401: ApiErrorType.unauthorized,
      403: ApiErrorType.forbidden,
      404: ApiErrorType.notFound,
      409: ApiErrorType.conflict,
      422: ApiErrorType.validation,
      429: ApiErrorType.rateLimited,
      503: ApiErrorType.serviceUnavailable,
    };

    for (final entry in statusCases.entries) {
      test('Maps HTTP ${entry.key} correctly', () {
        final exception = DioException(
          requestOptions: RequestOptions(path: '/test'),
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: entry.key,
            data: {'message': 'Test error'},
          ),
          type: DioExceptionType.badResponse,
        );

        final result = ApiException.fromDio(exception);

        expect(result.statusCode, entry.key);
        expect(result.type, entry.value);
        expect(result.message, 'Test error');
      });
    }

    test('Maps connection error to network error', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final result = ApiException.fromDio(exception);

      expect(result.type, ApiErrorType.network);
      expect(result.statusCode, isNull);
    });

    test('Maps timeout to timeout error', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final result = ApiException.fromDio(exception);

      expect(result.type, ApiErrorType.timeout);
    });

    test('Extracts validation errors for individual fields', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 422,
          data: {
            'message': 'Validation failed',
            'errors': {
              'email': ['Invalid email address'],
              'password': ['Password is too short'],
            },
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final result = ApiException.fromDio(exception);

      expect(result.type, ApiErrorType.validation);
      expect(result.fieldErrors['email'], ['Invalid email address']);
      expect(result.fieldErrors['password'], ['Password is too short']);
    });
  });
}
