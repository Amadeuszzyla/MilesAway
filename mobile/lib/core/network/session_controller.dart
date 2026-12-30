import 'package:flutter/foundation.dart';

import 'session_repository.dart';
import 'session_state.dart';

class SessionController extends ChangeNotifier {
  final SessionRepository _sessionRepository;

  SessionState? _state;
  bool _isLoading = true;
  bool _isDisposed = false;

  // Identyfikator najnowszej operacji sesji.
  int _operationGeneration = 0;

  SessionController(this._sessionRepository);

  SessionState? get state => _state;
  bool get isLoading => _isLoading;

  Future<void> restoreSession() async {
    final operation = ++_operationGeneration;

    _isLoading = true;
    _notifyListeners();

    try {
      final result = await _sessionRepository.restoreSession();

      if (operation == _operationGeneration) {
        _state = result;
      }
    } catch (_) {
      if (operation == _operationGeneration) {
        _state = const SessionState.unavailable();
      }
    } finally {
      if (operation == _operationGeneration) {
        _isLoading = false;
        _notifyListeners();
      }
    }
  }

  Future<void> switchAccount(String newToken) async {
    final operation = ++_operationGeneration;

    _state = const SessionState.unauthenticated();
    _isLoading = true;
    _notifyListeners();

    try {
      final result = await _sessionRepository.switchAccount(newToken);

      if (operation == _operationGeneration) {
        _state = result;
      }
    } catch (_) {
      if (operation == _operationGeneration) {
        _state = const SessionState.unavailable();
      }
    } finally {
      if (operation == _operationGeneration) {
        _isLoading = false;
        _notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    final operation = ++_operationGeneration;

    _state = const SessionState.unauthenticated();
    _isLoading = true;
    _notifyListeners();

    try {
      await _sessionRepository.logout();
    } finally {
      if (operation == _operationGeneration) {
        _isLoading = false;
        _notifyListeners();
      }
    }
  }

  Future<void> handleUnauthorized(String? usedToken) async {
    final operation = ++_operationGeneration;

    try {
      final result = await _sessionRepository.handleUnauthorized(usedToken);

      if (operation == _operationGeneration &&
          result.status == SessionStatus.unauthenticated) {
        _state = result;
        _isLoading = false;
        _notifyListeners();
      }
    } catch (_) {}
  }

  void _notifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
