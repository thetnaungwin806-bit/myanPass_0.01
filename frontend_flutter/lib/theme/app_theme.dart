import 'package:flutter/material.dart';

/// Semantic colors and Material 3 theme configuration for MyanPass.
///
/// Designed around a clean governance/tech aesthetic with a light surface,
/// deep navy primary color, and teal (#0D9488) accent.
class AppTheme {
  AppTheme._();

  // Brand & Surface Palette
  static const Color primaryNavy = Color(0xFF0F2547);
  static const Color primaryNavyLight = Color(0xFF1E3A6E);
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color borderSlate = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Status Badge Palette
  static const Color verifiedFg = Color(0xFF0F766E);
  static const Color verifiedBg = Color(0xFFCCFBF1);
  static const Color verifiedBorder = Color(0xFF99F6E4);

  static const Color flaggedFg = Color(0xFFB91C1C);
  static const Color flaggedBg = Color(0xFFFEE2E2);
  static const Color flaggedBorder = Color(0xFFFECACA);

  static const Color pendingFg = Color(0xFFB45309);
  static const Color pendingBg = Color(0xFFFEF3C7);
  static const Color pendingBorder = Color(0xFFFDE68A);

  /// Light Material 3 theme for MyanPass.
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryNavy,
      brightness: Brightness.light,
      primary: primaryNavy,
      onPrimary: Colors.white,
      secondary: accentTeal,
      onSecondary: Colors.white,
      surface: surfaceWhite,
      onSurface: textPrimary,
      error: flaggedFg,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderSlate, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryNavy,
          side: const BorderSide(color: borderSlate, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentTeal,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSlate),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSlate),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentTeal, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceSubtle,
        side: const BorderSide(color: borderSlate),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderSlate,
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// Returns a [StatusBadgeStyle] for the three verification states.
  static StatusBadgeStyle statusBadgeStyle(String statusLabel) {
    switch (statusLabel.toLowerCase()) {
      case 'verified':
        return const StatusBadgeStyle(
          label: 'Verified',
          foreground: verifiedFg,
          background: verifiedBg,
          border: verifiedBorder,
          icon: Icons.verified_outlined,
        );
      case 'flagged':
      case 'flagged for review':
        return const StatusBadgeStyle(
          label: 'Flagged for Review',
          foreground: flaggedFg,
          background: flaggedBg,
          border: flaggedBorder,
          icon: Icons.flag_outlined,
        );
      case 'pending':
      default:
        return const StatusBadgeStyle(
          label: 'Pending',
          foreground: pendingFg,
          background: pendingBg,
          border: pendingBorder,
          icon: Icons.schedule_outlined,
        );
    }
  }
}

/// Visual tokens for rendering verification status badges consistently.
class StatusBadgeStyle {
  const StatusBadgeStyle({
    required this.label,
    required this.foreground,
    required this.background,
    required this.border,
    required this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color border;
  final IconData icon;

  /// Builds a Material 3 styled pill badge for the status.
  Widget buildBadge({EdgeInsetsGeometry? padding}) {
    return Container(
      padding: padding ??
          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
