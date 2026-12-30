import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/network/api_client.dart';
import 'package:miles_away/core/network/token_storage.dart';

class FakeTokenStorage implements TokenStorage {
  String? token;
  Object? readTokenError;

  FakeTokenStorage({this.token});

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<String?> readToken() async {
    if (readTokenError != null) {
      throw readTokenError!;
    }
    return token;
  }

  @override
  Future<void> deleteToken() async {
    token = null;
  }
}

class RecordingAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> requests = [];
  int statusCode = 200;
  String responseBody = '{"status":"ok","timestamp":"2026-12-13T10:00:00Z"}';

  RecordingAdapter({
    this.statusCode = 200,
    this.responseBody = '{"status":"ok"}',
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add({
      'path': options.uri.path,
      'uri': options.uri.toString(),
      'authorization': options.headers['Authorization'],
    });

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
  late FakeTokenStorage tokenStorage;
  late RecordingAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    tokenStorage = FakeTokenStorage(token: 'first-test-token');
    adapter = RecordingAdapter();

    apiClient = ApiClient(tokenStorage: tokenStorage);

    apiClient.dio.httpClientAdapter = adapter;
  });

  tearDown(() {
    apiClient.dio.close();
  });

  test('Public endpoint health does not include Bearer token', () async {
    await apiClient.dio.get('health');

    expect(adapter.requests.single['authorization'], isNull);
  });

  test(
    'Public endpoint health preserves explicitly provided Authorization token',
    () async {
      await apiClient.dio.get(
        'health',
        options: Options(
          headers: {'Authorization': 'Bearer explicit-health-token'},
        ),
      );

      expect(
        adapter.requests.single['authorization'],
        'Bearer explicit-health-token',
      );
    },
  );

  test('Protected endpoint me includes Bearer token', () async {
    await apiClient.dio.get('me');

    expect(adapter.requests.single['authorization'], 'Bearer first-test-token');
  });

  test(
    'Does not add Authorization header without token on protected endpoint',
    () async {
      tokenStorage.token = null;

      await apiClient.dio.get('me');

      expect(adapter.requests.single['authorization'], isNull);
    },
  );

  test('Preserves API version prefix in request URL', () async {
    await apiClient.dio.get('health');

    expect(adapter.requests.single['path'], '/api/v1/health');
  });

  test('Uses updated token on subsequent requests', () async {
    await apiClient.dio.get('me');

    tokenStorage.token = 'second-test-token';

    await apiClient.dio.get('me');

    expect(adapter.requests, hasLength(2));
    expect(adapter.requests[0]['authorization'], 'Bearer first-test-token');
    expect(adapter.requests[1]['authorization'], 'Bearer second-test-token');
  });

  test('Does not send Authorization after token is deleted', () async {
    await apiClient.dio.get('me');

    await tokenStorage.deleteToken();

    await apiClient.dio.get('me');

    expect(adapter.requests, hasLength(2));
    expect(adapter.requests[0]['authorization'], 'Bearer first-test-token');
    expect(adapter.requests[1]['authorization'], isNull);
  });

  test('Preserves explicitly provided Authorization token', () async {
    await apiClient.dio.get(
      'me',
      options: Options(headers: {'Authorization': 'Bearer old-account-token'}),
    );

    expect(
      adapter.requests.single['authorization'],
      'Bearer old-account-token',
    );

    expect(tokenStorage.token, 'first-test-token');
  });

  test(
    'Rejects request with DioException when tokenStorage throws exception',
    () async {
      tokenStorage.readTokenError = Exception('Storage read failed');

      await expectLater(
        apiClient.dio.get('me'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.unknown,
          ),
        ),
      );
    },
  );

  test(
    'Triggers onUnauthorized callback on 401 for protected endpoint',
    () async {
      String? unauthorizedToken;
      adapter.statusCode = 401;

      apiClient = ApiClient(
        tokenStorage: tokenStorage,
        onUnauthorized: (token) {
          unauthorizedToken = token;
        },
      );
      apiClient.dio.httpClientAdapter = adapter;

      try {
        await apiClient.dio.get('me');
      } catch (_) {}

      expect(unauthorizedToken, 'first-test-token');
    },
  );

  test(
    'Does not trigger onUnauthorized callback for 401 on auth/logout',
    () async {
      var onUnauthorizedCalled = false;
      adapter.statusCode = 401;

      apiClient = ApiClient(
        tokenStorage: tokenStorage,
        onUnauthorized: (_) {
          onUnauthorizedCalled = true;
        },
      );
      apiClient.dio.httpClientAdapter = adapter;

      try {
        await apiClient.dio.post('auth/logout');
      } catch (_) {}

      expect(onUnauthorizedCalled, isFalse);
    },
  );
}
