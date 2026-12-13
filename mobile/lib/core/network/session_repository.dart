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

  int _operationGeneration = 0;
  Future<void> _mutationQueue = Future<void>.value();

  SessionRepository({
    required ApiService apiService,
    required TokenStorage tokenStorage,
    required UserDataStorage userDataStorage,
  }) : _apiService = apiService,
       _tokenStorage = tokenStorage,
       _userDataStorage = userDataStorage;

  Future<SessionState> restoreSession() async {
    final operation = ++_operationGeneration;
    String? token;

    try {
      token = await _tokenStorage.readToken();

      if (operation != _operationGeneration) {
        return const SessionState.unavailable();
      }

      if (token == null || token.isEmpty) {
        return const SessionState.unauthenticated();
      }

      final user = await _apiService.getCurrentUser(token: token);

      if (operation != _operationGeneration) {
        return const SessionState.unavailable();
      }

      final currentToken = await _tokenStorage.readToken();

      if (operation != _operationGeneration || currentToken != token) {
        return const SessionState.unavailable();
      }

      return SessionState.authenticated(user);
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.unauthorized) {
        try {
          await _clearLocalSessionIfCurrent(
            operation,
            token: token,
            tokenReadSucceeded: true,
          );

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
    final operation = ++_operationGeneration;

    if (newToken.isEmpty) {
      try {
        await _runExclusive(() async {
          if (operation == _operationGeneration) {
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
        if (operation != _operationGeneration) {
          return false;
        }

        await _clearLocalSession();

        if (operation != _operationGeneration) {
          return false;
        }

        await _tokenStorage.saveToken(newToken);

        return operation == _operationGeneration;
      });

      if (!prepared) {
        return const SessionState.unavailable();
      }

      final user = await _apiService.getCurrentUser(token: newToken);

      if (operation != _operationGeneration) {
        return const SessionState.unavailable();
      }

      final currentToken = await _tokenStorage.readToken();

      if (operation != _operationGeneration || currentToken != newToken) {
        return const SessionState.unavailable();
      }

      return SessionState.authenticated(user);
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.unauthorized) {
        try {
          await _clearLocalSessionIfCurrent(
            operation,
            token: newToken,
            tokenReadSucceeded: true,
          );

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
    final operation = ++_operationGeneration;
    String? token;
    bool readTokenSucceeded = false;

    try {
      try {
        token = await _tokenStorage.readToken();
        readTokenSucceeded = true;
      } catch (_) {
        readTokenSucceeded = false;
      }

      if (readTokenSucceeded && token != null && token.isNotEmpty) {
        try {
          await _apiService.logout(token: token);
        } catch (_) {
          // Ignorujemy błędy sieciowe/zdalne API logout, jeśli lokalna sesja
          // zostanie pomyślnie wyczyszczona. Ewentualny błąd czyszczenia lokalnego
          // (w bloku finally) nie jest ukrywany.
        }
      }
    } finally {
      await _clearLocalSessionIfCurrent(
        operation,
        token: token,
        tokenReadSucceeded: readTokenSucceeded,
      );
    }
  }

  Future<void> _clearLocalSessionIfCurrent(
    int operation, {
    required String? token,
    required bool tokenReadSucceeded,
  }) async {
    await _runExclusive(() async {
      if (operation != _operationGeneration) {
        return;
      }

      if (tokenReadSucceeded) {
        final currentToken = await _tokenStorage.readToken();

        if (operation != _operationGeneration || currentToken != token) {
          return;
        }
      }

      await _clearLocalSession();
    });
  }

  Future<void> _clearLocalSession() async {
    try {
      await _tokenStorage.deleteToken();
    } finally {
      await _userDataStorage.clearUserData();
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
