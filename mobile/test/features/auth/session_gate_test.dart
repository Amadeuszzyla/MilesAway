import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miles_away/core/network/api_exception.dart';
import 'package:miles_away/core/network/session_controller.dart';
import 'package:miles_away/core/network/session_repository.dart';
import 'package:miles_away/core/network/session_state.dart';
import 'package:miles_away/features/auth/session_gate.dart';

class FakeSessionRepository implements SessionRepository {
  final SessionState state;

  FakeSessionRepository(this.state);

  @override
  Future<SessionState> restoreSession() async => state;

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
}
