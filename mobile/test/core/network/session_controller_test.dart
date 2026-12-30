import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/models/api_user.dart';
import 'package:miles_away/core/network/session_controller.dart';
import 'package:miles_away/core/network/session_repository.dart';
import 'package:miles_away/core/network/session_state.dart';

class FakeSessionRepository implements SessionRepository {
  Future<SessionState> Function()? onRestore;
  Future<SessionState> Function(String token)? onSwitchAccount;
  Future<void> Function()? onLogout;
  Future<SessionState> Function(String? usedToken)? onHandleUnauthorized;

  int restoreCalls = 0;
  int switchAccountCalls = 0;
  int logoutCalls = 0;
  int handleUnauthorizedCalls = 0;

  String? receivedToken;

  @override
  Future<SessionState> restoreSession() async {
    restoreCalls++;

    return onRestore?.call() ??
        Future.value(const SessionState.unauthenticated());
  }

  @override
  Future<SessionState> switchAccount(String newToken) async {
    switchAccountCalls++;
    receivedToken = newToken;

    return onSwitchAccount?.call(newToken) ??
        const SessionState.unauthenticated();
  }

  @override
  Future<void> logout() async {
    logoutCalls++;

    await onLogout?.call();
  }

  @override
  Future<SessionState> handleUnauthorized(String? usedToken) async {
    handleUnauthorizedCalls++;

    return onHandleUnauthorized?.call(usedToken) ??
        const SessionState.unauthenticated();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeSessionRepository repository;
  late SessionController controller;

  setUp(() {
    repository = FakeSessionRepository();
    controller = SessionController(repository);
  });

  tearDown(() {
    controller.dispose();
  });

  test('Starts in loading state without a session', () {
    expect(controller.isLoading, isTrue);
    expect(controller.state, isNull);
  });

  test('Restores unauthenticated state', () async {
    await controller.restoreSession();

    expect(repository.restoreCalls, 1);
    expect(controller.isLoading, isFalse);
    expect(controller.state?.status, SessionStatus.unauthenticated);
  });

  test('Restores authenticated state', () async {
    final user = ApiUser(
      id: 1,
      name: 'Kyrylo',
      username: 'kyrylo',
      email: 'kyrylo@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 13),
    );

    repository.onRestore = () async => SessionState.authenticated(user);

    await controller.restoreSession();

    expect(controller.isLoading, isFalse);
    expect(controller.state?.status, SessionStatus.authenticated);
    expect(controller.state?.user, same(user));
  });

  test('Sets unavailable state when restoration throws', () async {
    repository.onRestore = () async {
      throw Exception('Unexpected error');
    };

    await controller.restoreSession();

    expect(controller.isLoading, isFalse);
    expect(controller.state?.status, SessionStatus.unavailable);
  });

  test('Switches account and restores new authenticated user', () async {
    final newUser = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 13),
    );

    repository.onSwitchAccount = (token) async {
      return SessionState.authenticated(newUser);
    };

    await controller.switchAccount('new-account-token');

    expect(repository.switchAccountCalls, 1);
    expect(repository.receivedToken, 'new-account-token');
    expect(controller.isLoading, isFalse);
    expect(controller.state?.status, SessionStatus.authenticated);
    expect(controller.state?.user?.id, 2);
  });

  test('Hides previous user while switching account', () async {
    final completer = Completer<SessionState>();

    repository.onRestore = () async {
      return SessionState.authenticated(
        ApiUser(
          id: 1,
          name: 'Old User',
          username: 'olduser',
          email: 'old@example.com',
          bio: null,
          isPublic: true,
          createdAt: DateTime.utc(2026, 12, 12),
        ),
      );
    };

    repository.onSwitchAccount = (_) => completer.future;

    await controller.restoreSession();

    expect(controller.state?.user?.id, 1);

    final switchFuture = controller.switchAccount('new-token');

    expect(controller.state?.status, SessionStatus.unauthenticated);
    expect(controller.state?.user, isNull);
    expect(controller.isLoading, isTrue);

    completer.complete(const SessionState.unauthenticated());
    await switchFuture;

    expect(controller.isLoading, isFalse);
    expect(controller.state?.status, SessionStatus.unauthenticated);
  });

  test('Hides session state before completing logout', () async {
    final completer = Completer<void>();
    repository.onLogout = () => completer.future;

    final logoutFuture = controller.logout();

    expect(controller.state?.status, SessionStatus.unauthenticated);
    expect(controller.isLoading, isTrue);
    expect(repository.logoutCalls, 1);

    completer.complete();
    await logoutFuture;

    expect(controller.isLoading, isFalse);
  });

  test('Finishes local logout state when repository throws', () async {
    repository.onLogout = () async {
      throw Exception('Logout failed');
    };

    await expectLater(controller.logout(), throwsException);

    expect(controller.state?.status, SessionStatus.unauthenticated);
    expect(controller.isLoading, isFalse);
  });

  test('Ignores stale session restoration after logout', () async {
    final completer = Completer<SessionState>();

    final oldUser = ApiUser(
      id: 1,
      name: 'Old User',
      username: 'olduser',
      email: 'old@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 12),
    );

    repository.onRestore = () => completer.future;

    final restoreFuture = controller.restoreSession();

    expect(controller.isLoading, isTrue);

    await controller.logout();

    expect(controller.state?.status, SessionStatus.unauthenticated);
    expect(controller.isLoading, isFalse);

    completer.complete(SessionState.authenticated(oldUser));
    await restoreFuture;

    expect(controller.state?.status, SessionStatus.unauthenticated);
    expect(controller.state?.user, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('Ignores stale restoration after switching account', () async {
    final completer = Completer<SessionState>();

    final oldUser = ApiUser(
      id: 1,
      name: 'Old User',
      username: 'olduser',
      email: 'old@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 12),
    );

    final newUser = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 13),
    );

    repository.onRestore = () => completer.future;
    repository.onSwitchAccount = (_) async {
      return SessionState.authenticated(newUser);
    };

    final restoreFuture = controller.restoreSession();

    await controller.switchAccount('new-token');

    expect(controller.state?.user?.id, 2);

    completer.complete(SessionState.authenticated(oldUser));
    await restoreFuture;

    expect(controller.state?.status, SessionStatus.authenticated);
    expect(controller.state?.user?.id, 2);
    expect(controller.isLoading, isFalse);
  });

  test('Stale 401 from previous account does not log out new account in SessionController', () async {
    final newUser = ApiUser(
      id: 2,
      name: 'New User',
      username: 'newuser',
      email: 'new@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 12, 13),
    );

    repository.onSwitchAccount = (token) async {
      return SessionState.authenticated(newUser);
    };

    repository.onHandleUnauthorized = (usedToken) async {
      if (usedToken == 'old-token') {
        return SessionState.authenticated(newUser);
      }
      return const SessionState.unauthenticated();
    };

    await controller.switchAccount('new-token');

    expect(controller.state?.status, SessionStatus.authenticated);
    expect(controller.state?.user?.id, 2);

    await controller.handleUnauthorized('old-token');

    expect(controller.state?.status, SessionStatus.authenticated);
    expect(controller.state?.user?.id, 2);
  });
}
