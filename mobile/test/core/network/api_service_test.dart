import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/network/api_client.dart';
import 'package:miles_away/core/network/api_exception.dart';
import 'package:miles_away/core/network/api_service.dart';

class RecordingAdapter implements HttpClientAdapter {
  final String responseBody;
  final int statusCode;

  RecordingAdapter({required this.responseBody, this.statusCode = 200});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late ApiClient apiClient;
  late ApiService apiService;

  ApiService createService({
    required String responseBody,
    int statusCode = 200,
  }) {
    apiClient = ApiClient();

    apiClient.dio.httpClientAdapter = RecordingAdapter(
      responseBody: responseBody,
      statusCode: statusCode,
    );

    return ApiService(apiClient);
  }

  tearDown(() {
    apiClient.dio.close();
  });

  test('Parses successful health response', () async {
    apiService = createService(
      responseBody: '{"status":"ok","timestamp":"2026-12-13T10:00:00Z"}',
    );

    final result = await apiService.checkHealth();

    expect(result.status, 'ok');
    expect(result.timestamp, DateTime.utc(2026, 12, 13, 10));
  });

  test('Maps health endpoint 503 response', () async {
    apiService = createService(
      responseBody: '{"message":"Service unavailable"}',
      statusCode: 503,
    );

    await expectLater(
      apiService.checkHealth(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiErrorType.serviceUnavailable,
        ),
      ),
    );
  });

  test('Rejects malformed health response', () async {
    apiService = createService(
      responseBody: '{"status":123,"timestamp":"invalid"}',
    );

    await expectLater(apiService.checkHealth(), throwsA(isA<ApiException>()));
  });

  test('Parses current user response', () async {
    apiService = createService(
      responseBody: '''
      {
        "data": {
          "id": 7,
          "name": "Test User",
          "username": "testuser",
          "email": "test@example.com",
          "bio": null,
          "is_public": true,
          "created_at": "2026-01-01T10:00:00Z"
        }
      }
      ''',
    );

    final result = await apiService.getCurrentUser();

    expect(result.id, 7);
    expect(result.name, 'Test User');
    expect(result.username, 'testuser');
    expect(result.email, 'test@example.com');
    expect(result.isPublic, isTrue);
  });

  test('Maps current user 401 response', () async {
    apiService = createService(
      responseBody: '{"message":"Unauthenticated."}',
      statusCode: 401,
    );

    await expectLater(
      apiService.getCurrentUser(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'type',
          ApiErrorType.unauthorized,
        ),
      ),
    );
  });

  test('Rejects malformed current user response', () async {
    apiService = createService(responseBody: '{"data":{"id":"invalid"}}');

    await expectLater(
      apiService.getCurrentUser(),
      throwsA(isA<ApiException>()),
    );
  });
}
