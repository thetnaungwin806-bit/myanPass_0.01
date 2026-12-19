import 'package:flutter/material.dart';

import 'screens/dashboard_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyanPassApp());
}

/// Root application widget for MyanPass.
class MyanPassApp extends StatelessWidget {
  const MyanPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyanPass — Record Digitization & Verification',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardShell(),
    );
  }
}
