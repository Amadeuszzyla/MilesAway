import '../models/api_user.dart';
import 'api_exception.dart';

enum SessionStatus { authenticated, unauthenticated, unavailable }

class SessionState {
  final SessionStatus status;
  final ApiUser? user;
  final ApiErrorType? errorType;

  const SessionState({required this.status, this.user, this.errorType});

  const SessionState.authenticated(this.user)
    : status = SessionStatus.authenticated,
      errorType = null;

  const SessionState.unauthenticated()
    : status = SessionStatus.unauthenticated,
      user = null,
      errorType = null;

  const SessionState.unavailable([this.errorType])
    : status = SessionStatus.unavailable,
      user = null;
}
