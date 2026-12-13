import 'package:flutter/material.dart';

import '../core/network/session_controller.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/session_gate.dart';

class MilesAwayApp extends StatefulWidget {
  final SessionController sessionController;

  const MilesAwayApp({super.key, required this.sessionController});

  @override
  State<MilesAwayApp> createState() => _MilesAwayAppState();
}

class _MilesAwayAppState extends State<MilesAwayApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MilesAway',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SessionGate(controller: widget.sessionController),
    );
  }

  @override
  void dispose() {
    widget.sessionController.dispose();
    super.dispose();
  }
}
