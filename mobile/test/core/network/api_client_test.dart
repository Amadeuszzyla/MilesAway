import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/network/api_client.dart';
import 'package:miles_away/core/network/token_storage.dart';

class FakeTokenStorage implements TokenStorage {
  String? token;

  FakeTokenStorage({this.token});

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> deleteToken() async {
    token = null;
  }
}

class RecordingAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> requests = [];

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
      '{"status":"ok","timestamp":"2026-12-13T10:00:00Z"}',
      200,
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

  test('Adds Bearer token to request', () async {
    await apiClient.dio.get('health');

    expect(adapter.requests.single['authorization'], 'Bearer first-test-token');
  });

  test('Does not add Authorization header without token', () async {
    tokenStorage.token = null;

    await apiClient.dio.get('health');

    expect(adapter.requests.single['authorization'], isNull);
  });

  test('Preserves API version prefix in request URL', () async {
    await apiClient.dio.get('health');

    expect(adapter.requests.single['path'], '/api/v1/health');
  });

  test('Uses updated token on subsequent requests', () async {
    await apiClient.dio.get('health');

    tokenStorage.token = 'second-test-token';

    await apiClient.dio.get('health');

    expect(adapter.requests, hasLength(2));
    expect(adapter.requests[0]['authorization'], 'Bearer first-test-token');
    expect(adapter.requests[1]['authorization'], 'Bearer second-test-token');
  });

  test('Does not send Authorization after token is deleted', () async {
    await apiClient.dio.get('health');

    await tokenStorage.deleteToken();

    await apiClient.dio.get('health');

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
}
