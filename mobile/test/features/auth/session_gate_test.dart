import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/models/api_user.dart';
import 'package:miles_away/core/network/api_exception.dart';
import 'package:miles_away/core/network/session_controller.dart';
import 'package:miles_away/core/network/session_repository.dart';
import 'package:miles_away/core/network/session_state.dart';
import 'package:miles_away/features/auth/session_gate.dart';

class FakeSessionRepository implements SessionRepository {
  SessionState state;

  FakeSessionRepository(this.state);

  @override
  Future<SessionState> restoreSession() async => state;

  @override
  Future<void> logout() async {
    state = const SessionState.unauthenticated();
  }

  @override
  Future<SessionState> switchAccount(String newToken) async {
    state = const SessionState.unauthenticated();
    return state;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Displays Brak dostępu on 403 Forbidden error', (
    WidgetTester tester,
  ) async {
    final controller = SessionController(
      FakeSessionRepository(
        const SessionState.unavailable(ApiErrorType.forbidden),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Brak dostępu'), findsOneWidget);
    expect(find.textContaining('Nie masz uprawnień'), findsOneWidget);
    expect(find.text('Spróbuj ponownie'), findsOneWidget);
  });

  testWidgets('Displays Błąd serwera on 503 Service Unavailable error', (
    WidgetTester tester,
  ) async {
    final controller = SessionController(
      FakeSessionRepository(
        const SessionState.unavailable(ApiErrorType.serviceUnavailable),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Błąd serwera'), findsOneWidget);
    expect(
      find.textContaining('Serwer jest obecnie niedostępny'),
      findsOneWidget,
    );
  });

  testWidgets('Displays Brak połączenia on Network error', (
    WidgetTester tester,
  ) async {
    final controller = SessionController(
      FakeSessionRepository(
        const SessionState.unavailable(ApiErrorType.network),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Brak połączenia'), findsOneWidget);
    expect(
      find.textContaining('Nie można połączyć się z serwerem'),
      findsOneWidget,
    );
  });

  testWidgets('Displays Brak połączenia on Timeout error', (
    WidgetTester tester,
  ) async {
    final controller = SessionController(
      FakeSessionRepository(
        const SessionState.unavailable(ApiErrorType.timeout),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Brak połączenia'), findsOneWidget);
    expect(
      find.textContaining('Przekroczono czas oczekiwania'),
      findsOneWidget,
    );
  });

  testWidgets('Pushed sub-routes are cleared when logout is called', (
    WidgetTester tester,
  ) async {
    final user = ApiUser(
      id: 1,
      name: 'Test User',
      username: 'testuser',
      email: 'test@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final repository = FakeSessionRepository(SessionState.authenticated(user));
    final controller = SessionController(repository);

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Otwórz szczegóły'));
    await tester.tap(find.text('Otwórz szczegóły'));
    await tester.pumpAndSettle();

    expect(find.text('Szczegóły'), findsOneWidget);

    await controller.logout();
    await tester.pumpAndSettle();

    expect(find.text('Szczegóły'), findsNothing);
    expect(find.text('Witaj w MilesAway'), findsOneWidget);
  });

  testWidgets('Pushed sub-routes are cleared when switchAccount is called', (
    WidgetTester tester,
  ) async {
    final user = ApiUser(
      id: 1,
      name: 'Test User',
      username: 'testuser',
      email: 'test@example.com',
      bio: null,
      isPublic: true,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final repository = FakeSessionRepository(SessionState.authenticated(user));
    final controller = SessionController(repository);

    await tester.pumpWidget(
      MaterialApp(home: SessionGate(controller: controller)),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Otwórz szczegóły'));
    await tester.tap(find.text('Otwórz szczegóły'));
    await tester.pumpAndSettle();

    expect(find.text('Szczegóły'), findsOneWidget);

    await controller.switchAccount('new-token');
    await tester.pumpAndSettle();

    expect(find.text('Szczegóły'), findsNothing);
    expect(find.text('Witaj w MilesAway'), findsOneWidget);
  });
}
