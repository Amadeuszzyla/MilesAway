// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'api_exception.dart';
import 'api_service.dart';
import 'session_state.dart';
import 'token_storage.dart';
import 'user_data_storage.dart';

class SessionRepository {
  final ApiService _apiService;
  final TokenStorage _tokenStorage;
  final UserDataStorage _userDataStorage;

  int _mutationGeneration = 0;
  bool _localSessionCleared = false;
  Future<void> _mutationQueue = Future<void>.value();

  SessionRepository({
    required ApiService apiService,
    required TokenStorage tokenStorage,
    required UserDataStorage userDataStorage,
  }) : _apiService = apiService,
       _tokenStorage = tokenStorage,
       _userDataStorage = userDataStorage;

  Future<SessionState> restoreSession() async {
    final operation = _mutationGeneration;
    String? token;

    try {
      token = await _tokenStorage.readToken();

      if (operation != _mutationGeneration) {
        return const SessionState.unavailable();
      }

      if (token == null || token.isEmpty) {
        return const SessionState.unauthenticated();
      }

      final user = await _apiService.getCurrentUser(token: token);

      if (operation != _mutationGeneration) {
        return const SessionState.unavailable();
      }

      final currentToken = await _tokenStorage.readToken();

      if (operation != _mutationGeneration || currentToken != token) {
        return const SessionState.unavailable();
      }

      return SessionState.authenticated(user);
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.unauthorized) {
        try {
          await _runExclusive(() async {
            if (operation == _mutationGeneration) {
              await _clearLocalSession();
            }
          });

          return const SessionState.unauthenticated();
        } catch (_) {
          return const SessionState.unavailable(ApiErrorType.unknown);
        }
      }

      return SessionState.unavailable(error.type);
    } catch (_) {
      return const SessionState.unavailable(ApiErrorType.unknown);
    }
  }

  Future<SessionState> switchAccount(String newToken) async {
    final operation = ++_mutationGeneration;

    if (newToken.isEmpty) {
      try {
        await _runExclusive(() async {
          if (operation == _mutationGeneration) {
            await _clearLocalSession();
          }
        });

        return const SessionState.unauthenticated();
      } catch (_) {
        return const SessionState.unavailable(ApiErrorType.unknown);
      }
    }

    try {
      final prepared = await _runExclusive(() async {
        if (operation != _mutationGeneration) {
          return false;
        }

        if (!_localSessionCleared) {
          await _clearLocalSession();
        }

        if (operation != _mutationGeneration) {
          return false;
        }

        await _tokenStorage.saveToken(newToken);
        _localSessionCleared = false;

        return operation == _mutationGeneration;
      });

      if (!prepared) {
        return const SessionState.unavailable();
      }

      final user = await _apiService.getCurrentUser(token: newToken);

      if (operation != _mutationGeneration) {
        return const SessionState.unavailable();
      }

      final currentToken = await _tokenStorage.readToken();

      if (operation != _mutationGeneration || currentToken != newToken) {
        return const SessionState.unavailable();
      }

      return SessionState.authenticated(user);
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.unauthorized) {
        try {
          await _runExclusive(() async {
            if (operation == _mutationGeneration) {
              await _clearLocalSession();
            }
          });

          return const SessionState.unauthenticated();
        } catch (_) {
          return const SessionState.unavailable(ApiErrorType.unknown);
        }
      }

      return SessionState.unavailable(error.type);
    } catch (_) {
      return const SessionState.unavailable(ApiErrorType.unknown);
    }
  }

  Future<void> logout() async {
    // Start reading immediately so a concurrent account switch
    // cannot consume the first storage read.
    final tokenFuture = _tokenStorage.readToken().then<String?>(
      (token) => token,
      onError: (_) => null,
    );

    final operation = ++_mutationGeneration;
    String? token;
    var shouldSendRemoteLogout = false;

    await _runExclusive(() async {
      if (operation != _mutationGeneration) {
        return;
      }

      token = await tokenFuture;

      if (operation != _mutationGeneration) {
        return;
      }

      await _clearLocalSession();
      shouldSendRemoteLogout = true;
    });

    if (shouldSendRemoteLogout && token != null && token!.isNotEmpty) {
      unawaited(_apiService.logout(token: token!).catchError((_) {}));
    }
  }

  Future<SessionState> handleUnauthorized(String? usedToken) async {
    final operation = _mutationGeneration;

    if (usedToken == null || usedToken.isEmpty) {
      return const SessionState.unavailable();
    }

    try {
      final cleared = await _runExclusive(() async {
        if (operation != _mutationGeneration) {
          return false;
        }

        final currentToken = await _tokenStorage.readToken();

        if (currentToken == null ||
            currentToken.isEmpty ||
            currentToken != usedToken) {
          return false;
        }

        await _clearLocalSession();
        return true;
      });

      if (cleared) {
        return const SessionState.unauthenticated();
      }

      return const SessionState.unavailable();
    } catch (_) {
      return const SessionState.unavailable(ApiErrorType.unknown);
    }
  }

  Future<void> _clearLocalSession() async {
    if (_localSessionCleared) {
      return;
    }

    try {
      await _tokenStorage.deleteToken();
    } finally {
      await _userDataStorage.clearUserData();
      _localSessionCleared = true;
    }
  }

  Future<T> _runExclusive<T>(Future<T> Function() action) async {
    final previous = _mutationQueue;
    final completer = Completer<void>();

    _mutationQueue = completer.future;

    await previous;

    try {
      return await action();
    } finally {
      completer.complete();
    }
  }
}
