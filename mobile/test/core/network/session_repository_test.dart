import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/models/api_user.dart';
import 'package:miles_away/core/network/api_exception.dart';
import 'package:miles_away/core/network/api_service.dart';
import 'package:miles_away/core/network/session_repository.dart';
import 'package:miles_away/core/network/session_state.dart';
import 'package:miles_away/core/network/token_storage.dart';
import 'package:miles_away/core/network/user_data_storage.dart';

class FakeApiService implements ApiService {
  ApiUser? user;
  ApiException? getCurrentUserError;
  ApiException? logoutError;

  Future<ApiUser> Function(int callNumber)? onGetCurrentUser;
  Future<void> Function(String? token)? onLogout;

  int getCurrentUserCalls = 0;
  int logoutCalls = 0;

  final List<String?> logoutTokens = [];

  @override
  Future<ApiUser> getCurrentUser({String? token}) async {
    getCurrentUserCalls++;

    if (onGetCurrentUser != null) {
      return onGetCurrentUser!(getCurrentUserCalls);
    }

    if (getCurrentUserError != null) {
      throw getCurrentUserError!;
    }

    return user!;
  }

  @override
  Future<void> logout({String? token}) async {
    logoutCalls++;
    logoutTokens.add(token);

    if (onLogout != null) {
      await onLogout!(token);
      return;
    }

    if (logoutError != null) {
      throw logoutError!;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTokenStorage implements TokenStorage {
  String? token;
  int deleteCalls = 0;
  int readCalls = 0;
  int? failReadOnCall;
  Object? readTokenError;

  FakeTokenStorage({this.token});

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<String?> readToken() async {
    readCalls++;
    if (failReadOnCall != null && readCalls == failReadOnCall) {
      throw readTokenError ?? Exception('Storage read failed');
    }
    if (readTokenError != null && failReadOnCall == null) {
      throw readTokenError!;
    }
    return token;
  }

  @override
  Future<void> deleteToken() async {
    deleteCalls++;
    token = null;
  }
}

class FakeUserDataStorage implements UserDataStorage {
  int clearCalls = 0;
  Object? clearUserDataError;

  @override
  Future<void> clearUserData() async {
    clearCalls++;
    if (clearUserDataError != null) {
      throw clearUserDataError!;
    }
  }
}

void main() {
  late FakeApiService apiService;
  late FakeTokenStorage tokenStorage;
  late FakeUserDataStorage userDataStorage;
  late SessionRepository repository;

  setUp(() {
    apiService = FakeApiService();
    tokenStorage = FakeTokenStorage(token: 'test-token');
    userDataStorage = FakeUserDataStorage();

    repository = SessionRepository(
      apiService: apiService,
      tokenStorage: tokenStorage,
      userDataStorage: userDataStorage,
    );
  });

  test('No token returns unauthenticated without calling API', () async {
    tokenStorage.token = null;

    final result = await repository.restoreSession();

    expect(result.status, SessionStatus.unauthenticated);
    expect(apiService.getCurrentUserCalls, 0);
    expect(tokenStorage.deleteCalls, 0);
  });

  test('Valid token restores authenticated session', () async {
    apiService.user = ApiUser(
      id: 1,
      name: 'Test User',
      username: 'testuser',
      email: 'test@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final result = await repository.restoreSession();

    expect(result.status, SessionStatus.authenticated);
    expect(result.user?.id, 1);
    expect(tokenStorage.token, 'test-token');
    expect(tokenStorage.deleteCalls, 0);
  });

  test('401 clears token and user data', () async {
    apiService.getCurrentUserError = const ApiException(
      type: ApiErrorType.unauthorized,
      statusCode: 401,
      message: 'Unauthorized',
    );

    final result = await repository.restoreSession();

    expect(result.status, SessionStatus.unauthenticated);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test(
    '403 preserves token and returns unavailable with forbidden error',
    () async {
      apiService.getCurrentUserError = const ApiException(
        type: ApiErrorType.forbidden,
        statusCode: 403,
        message: 'Forbidden',
      );

      final result = await repository.restoreSession();

      expect(result.status, SessionStatus.unavailable);
      expect(result.errorType, ApiErrorType.forbidden);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);
    },
  );

  test(
    '503 preserves token and returns unavailable with serviceUnavailable error',
    () async {
      apiService.getCurrentUserError = const ApiException(
        type: ApiErrorType.serviceUnavailable,
        statusCode: 503,
        message: 'Service Unavailable',
      );

      final result = await repository.restoreSession();

      expect(result.status, SessionStatus.unavailable);
      expect(result.errorType, ApiErrorType.serviceUnavailable);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);
    },
  );

  test(
    'Network error preserves token and returns unavailable with network error',
    () async {
      apiService.getCurrentUserError = const ApiException(
        type: ApiErrorType.network,
        message: 'Offline',
      );

      final result = await repository.restoreSession();

      expect(result.status, SessionStatus.unavailable);
      expect(result.errorType, ApiErrorType.network);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);
    },
  );

  test(
    'Timeout preserves token and returns unavailable with timeout error',
    () async {
      apiService.getCurrentUserError = const ApiException(
        type: ApiErrorType.timeout,
        message: 'Timeout',
      );

      final result = await repository.restoreSession();

      expect(result.status, SessionStatus.unavailable);
      expect(result.errorType, ApiErrorType.timeout);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);
    },
  );

  test(
    'Switching account clears previous data before saving new token',
    () async {
      apiService.user = ApiUser(
        id: 2,
        name: 'New User',
        username: 'newuser',
        email: 'new@example.com',
        bio: null,
        isPublic: true,
        createdAt: DateTime.utc(2026, 1, 2),
      );

      final result = await repository.switchAccount('new-token');

      expect(result.status, SessionStatus.authenticated);
      expect(result.user?.id, 2);
      expect(tokenStorage.token, 'new-token');
      expect(tokenStorage.deleteCalls, 1);
      expect(userDataStorage.clearCalls, 1);
      expect(apiService.getCurrentUserCalls, 1);
    },
  );

  test('Switching account with invalid token clears new session', () async {
    apiService.getCurrentUserError = const ApiException(
      type: ApiErrorType.unauthorized,
      statusCode: 401,
      message: 'Unauthorized',
    );

    final result = await repository.switchAccount('invalid-token');

    expect(result.status, SessionStatus.unauthenticated);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.deleteCalls, 2);
    expect(userDataStorage.clearCalls, 2);
  });

  test('Switching account while offline preserves new token', () async {
    apiService.getCurrentUserError = const ApiException(
      type: ApiErrorType.network,
      message: 'Offline',
    );

    final result = await repository.switchAccount('new-token');

    expect(result.status, SessionStatus.unavailable);
    expect(result.errorType, ApiErrorType.network);
    expect(tokenStorage.token, 'new-token');
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test('Logout clears local session after successful API request', () async {
    await repository.logout();

    expect(apiService.logoutCalls, 1);
    expect(apiService.logoutTokens, ['test-token']);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test(
    'Logout without token does not call API logout but clears local session',
    () async {
      tokenStorage.token = null;

      await repository.logout();

      expect(apiService.logoutCalls, 0);
      expect(tokenStorage.deleteCalls, 1);
      expect(userDataStorage.clearCalls, 1);
    },
  );

  test('Logout when readToken fails still clears local session if operation current', () async {
    tokenStorage.readTokenError = Exception('Read token failed');

    await repository.logout();

    expect(apiService.logoutCalls, 0);
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test('Logout when readToken fails does not delete new token if account switched concurrently', () async {
    apiService.user = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 2),
    );
    tokenStorage.token = 'old-token';
    tokenStorage.failReadOnCall = 1;
    tokenStorage.readTokenError = Exception('Storage read failed');

    final logoutFuture = repository.logout();

    final switchResult = await repository.switchAccount('new-token');
    await logoutFuture;

    expect(switchResult.status, SessionStatus.authenticated);
    expect(tokenStorage.token, 'new-token');
  });

  test(
    'Logout when API request fails still clears local session without error',
    () async {
      apiService.logoutError = const ApiException(
        type: ApiErrorType.network,
        message: 'Offline',
      );

      await repository.logout();

      expect(apiService.logoutCalls, 1);
      expect(tokenStorage.token, isNull);
      expect(tokenStorage.deleteCalls, 1);
      expect(userDataStorage.clearCalls, 1);
    },
  );

  test('Logout throws exception when local data cleanup fails', () async {
    userDataStorage.clearUserDataError = Exception('Local data clear failed');

    await expectLater(repository.logout(), throwsA(isA<Exception>()));

    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test('Logout without token during concurrent new token save does not call API nor delete new token', () async {
    tokenStorage.token = null;

    final logoutFuture = repository.logout();

    apiService.user = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 2),
    );

    final switchResult = await repository.switchAccount('new-token');
    await logoutFuture;

    expect(switchResult.status, SessionStatus.authenticated);
    expect(apiService.logoutCalls, 0);
    expect(tokenStorage.token, 'new-token');
  });

  test(
    'Stale logout uses previous token and does not clear new account session',
    () async {
      final logoutRequest = Completer<void>();
      final logoutRequestStarted = Completer<void>();

      apiService.onLogout = (token) {
        if (!logoutRequestStarted.isCompleted) {
          logoutRequestStarted.complete();
        }

        return logoutRequest.future;
      };

      final logoutFuture = repository.logout();

      await logoutRequestStarted.future;

      apiService.user = ApiUser(
        id: 2,
        name: 'New User',
        username: 'newuser',
        email: 'new@example.com',
        bio: null,
        isPublic: true,
        createdAt: DateTime.utc(2026, 1, 2),
      );

      final switchResult = await repository.switchAccount('new-token');

      expect(switchResult.status, SessionStatus.authenticated);
      expect(switchResult.user?.id, 2);
      expect(tokenStorage.token, 'new-token');

      logoutRequest.complete();
      await logoutFuture;

      expect(apiService.logoutTokens, ['test-token']);

      expect(tokenStorage.token, 'new-token');
      expect(tokenStorage.deleteCalls, 1);
      expect(userDataStorage.clearCalls, 1);
    },
  );

  test('Switching account with empty token clears previous session', () async {
    final result = await repository.switchAccount('');

    expect(result.status, SessionStatus.unauthenticated);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
    expect(apiService.getCurrentUserCalls, 0);
  });

  test(
    'Stale 401 from previous account does not clear new account token',
    () async {
      final oldRequest = Completer<ApiUser>();
      final oldRequestStarted = Completer<void>();

      final newUser = ApiUser(
        id: 2,
        name: 'New User',
        username: 'newuser',
        email: 'new@example.com',
        bio: null,
        isPublic: true,
        createdAt: DateTime.utc(2026, 1, 2),
      );

      apiService.onGetCurrentUser = (callNumber) {
        if (callNumber == 1) {
          if (!oldRequestStarted.isCompleted) {
            oldRequestStarted.complete();
          }

          return oldRequest.future;
        }

        return Future.value(newUser);
      };

      final restoreFuture = repository.restoreSession();

      await oldRequestStarted.future;

      final switchResult = await repository.switchAccount('new-token');

      expect(switchResult.status, SessionStatus.authenticated);
      expect(switchResult.user?.id, 2);
      expect(tokenStorage.token, 'new-token');

      oldRequest.completeError(
        const ApiException(
          type: ApiErrorType.unauthorized,
          statusCode: 401,
          message: 'Unauthorized',
        ),
      );

      final restoreResult = await restoreFuture;

      expect(restoreResult.status, SessionStatus.unauthenticated);

      expect(tokenStorage.token, 'new-token');
      expect(tokenStorage.deleteCalls, 1);
      expect(userDataStorage.clearCalls, 1);
    },
  );

  test(
    'handleUnauthorized with null or empty usedToken does not clear session',
    () async {
      final nullResult = await repository.handleUnauthorized(null);

      expect(nullResult.status, SessionStatus.unavailable);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);

      final emptyResult = await repository.handleUnauthorized('');

      expect(emptyResult.status, SessionStatus.unavailable);
      expect(tokenStorage.token, 'test-token');
      expect(tokenStorage.deleteCalls, 0);
      expect(userDataStorage.clearCalls, 0);
    },
  );

  test('handleUnauthorized with stale usedToken does not clear new account session', () async {
    apiService.user = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 2),
    );

    final switchResult = await repository.switchAccount('new-token');
    expect(switchResult.status, SessionStatus.authenticated);
    expect(tokenStorage.token, 'new-token');

    final result = await repository.handleUnauthorized('old-token');

    expect(result.status, SessionStatus.unavailable);
    expect(tokenStorage.token, 'new-token');
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });

  test('handleUnauthorized with active usedToken clears session', () async {
    final result = await repository.handleUnauthorized('test-token');

    expect(result.status, SessionStatus.unauthenticated);
    expect(tokenStorage.token, isNull);
    expect(tokenStorage.deleteCalls, 1);
    expect(userDataStorage.clearCalls, 1);
  });
}
