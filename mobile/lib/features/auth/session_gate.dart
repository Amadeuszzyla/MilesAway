import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/session_controller.dart';
import '../../core/network/session_state.dart';
import '../../core/widgets/app_state_view.dart';
import '../navigation/main_navigation.dart';
import 'unauthenticated_screen.dart';

class SessionGate extends StatefulWidget {
  final SessionController controller;

  const SessionGate({super.key, required this.controller});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  SessionStatus? _previousStatus;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleSessionChange);
    widget.controller.restoreSession();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleSessionChange);
    super.dispose();
  }

  void _handleSessionChange() {
    final currentStatus = widget.controller.state?.status;

    if (_previousStatus == SessionStatus.authenticated &&
        currentStatus != null &&
        currentStatus != SessionStatus.authenticated) {
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }

    _previousStatus = currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final controller = widget.controller;

        if (controller.isLoading || controller.state == null) {
          return const Scaffold(body: AppStateView(type: AppStateType.loading));
        }

        final state = controller.state!;

        switch (state.status) {
          case SessionStatus.authenticated:
            return const MainNavigation();

          case SessionStatus.unauthenticated:
            return const UnauthenticatedScreen();

          case SessionStatus.unavailable:
            final (title, message) = _mapErrorToContent(state.errorType);

            return Scaffold(
              body: AppStateView(
                type: AppStateType.error,
                title: title,
                message: message,
                onRetry: controller.restoreSession,
              ),
            );
        }
      },
    );
  }

  (String, String) _mapErrorToContent(ApiErrorType? errorType) {
    switch (errorType) {
      case ApiErrorType.forbidden:
        return (
          'Brak dostępu',
          'Nie masz uprawnień do uzyskania dostępu do konta. Skontaktuj się z obsługą.',
        );
      case ApiErrorType.serviceUnavailable:
      case ApiErrorType.server:
        return (
          'Błąd serwera',
          'Serwer jest obecnie niedostępny. Spróbuj ponownie za chwilę.',
        );
      case ApiErrorType.timeout:
        return (
          'Brak połączenia',
          'Przekroczono czas oczekiwania na odpowiedź serwera. Spróbuj ponownie.',
        );
      case ApiErrorType.network:
        return (
          'Brak połączenia',
          'Nie można połączyć się z serwerem. Sprawdź połączenie internetowe i spróbuj ponownie.',
        );
      default:
        return (
          'Brak połączenia',
          'Nie można zweryfikować sesji. Sprawdź połączenie internetowe i spróbuj ponownie.',
        );
    }
  }
}
