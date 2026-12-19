import 'package:flutter/material.dart';

import 'controllers/clerk_controller.dart';
import 'screens/dashboard_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyanPassApp());
}

/// Root application widget for the MyanPass Clerk Portal (စာရေးလုပ်ငန်းခွင်).
class MyanPassApp extends StatefulWidget {
  const MyanPassApp({super.key});

  @override
  State<MyanPassApp> createState() => _MyanPassAppState();
}

class _MyanPassAppState extends State<MyanPassApp> {
  late final ClerkAppController _controller = ClerkAppController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _controller.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'MyanPass — စာရေးလုပ်ငန်းခွင် (Clerk Portal)',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: DashboardShell(controller: _controller),
        );
      },
    );
  }
}
