import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/network/api_client.dart';
import 'core/network/api_service.dart';
import 'core/network/session_controller.dart';
import 'core/network/session_repository.dart';
import 'core/network/token_storage.dart';
import 'core/network/user_data_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = SecureTokenStorage();

  late final SessionController sessionController;

  final apiClient = ApiClient(
    tokenStorage: tokenStorage,
    onUnauthorized: (token) {
      sessionController.handleUnauthorized(token);
    },
  );

  final apiService = ApiService(apiClient);

  final sessionRepository = SessionRepository(
    apiService: apiService,
    tokenStorage: tokenStorage,
    userDataStorage: const EmptyUserDataStorage(),
  );

  sessionController = SessionController(sessionRepository);

  runApp(MilesAwayApp(sessionController: sessionController));
}
