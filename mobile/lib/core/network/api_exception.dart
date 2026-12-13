import 'package:dio/dio.dart';

enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  serviceUnavailable,
  server,
  unknown,
}

class ApiException implements Exception {
  final ApiErrorType type;
  final int? statusCode;
  final String message;
  final Map<String, List<String>> fieldErrors;

  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  factory ApiException.fromDio(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final data = exception.response?.data;

    final fieldErrors = <String, List<String>>{};

    if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;

      for (final entry in errors.entries) {
        final value = entry.value;

        if (value is List) {
          fieldErrors[entry.key.toString()] = value
              .map((item) => item.toString())
              .toList();
        } else if (value is String) {
          fieldErrors[entry.key.toString()] = [value];
        }
      }
    }

    final serverMessage = data is Map && data['message'] is String
        ? data['message'] as String
        : null;

    if (exception.type == DioExceptionType.connectionError) {
      return const ApiException(
        type: ApiErrorType.network,
        message: 'Brak połączenia z serwerem.',
      );
    }

    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout) {
      return const ApiException(
        type: ApiErrorType.timeout,
        message: 'Przekroczono czas oczekiwania na odpowiedź serwera.',
      );
    }

    final type = switch (statusCode) {
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      409 => ApiErrorType.conflict,
      422 => ApiErrorType.validation,
      429 => ApiErrorType.rateLimited,
      503 => ApiErrorType.serviceUnavailable,
      _ when statusCode != null && statusCode >= 500 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };

    return ApiException(
      type: type,
      statusCode: statusCode,
      message: serverMessage ?? 'Wystąpił błąd podczas komunikacji z API.',
      fieldErrors: fieldErrors,
    );
  }

  @override
  String toString() => 'ApiException($type, statusCode: $statusCode)';
}
