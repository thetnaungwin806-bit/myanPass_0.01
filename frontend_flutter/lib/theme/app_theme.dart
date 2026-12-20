import 'package:flutter/material.dart';

/// Calm neutral design tokens inspired by Notion / Linear / ChatGPT.
@immutable
class MyanPassPalette extends ThemeExtension<MyanPassPalette> {
  const MyanPassPalette({
    required this.sidebarBg,
    required this.canvasBg,
    required this.surface,
    required this.subtleSurface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSoft,
    required this.successFg,
    required this.successBg,
    required this.dangerFg,
    required this.dangerBg,
    required this.warningFg,
    required this.warningBg,
  });

  final Color sidebarBg;
  final Color canvasBg;
  final Color surface;
  final Color subtleSurface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentSoft;
  final Color successFg;
  final Color successBg;
  final Color dangerFg;
  final Color dangerBg;
  final Color warningFg;
  final Color warningBg;

  static const MyanPassPalette light = MyanPassPalette(
    sidebarBg: Color(0xFFF7F8FA),
    canvasBg: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    subtleSurface: Color(0xFFF3F4F6),
    border: Color(0xFFE5E7EB),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    accent: Color(0xFF1E3A5F),
    accentSoft: Color(0xFFEBF0F6),
    successFg: Color(0xFF15803D),
    successBg: Color(0xFFECFDF5),
    dangerFg: Color(0xFFB91C1C),
    dangerBg: Color(0xFFFEF2F2),
    warningFg: Color(0xFFB45309),
    warningBg: Color(0xFFFFFBEB),
  );

  static const MyanPassPalette dark = MyanPassPalette(
    sidebarBg: Color(0xFF111318),
    canvasBg: Color(0xFF161920),
    surface: Color(0xFF1C2029),
    subtleSurface: Color(0xFF232833),
    border: Color(0xFF262B36),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9CA3AF),
    accent: Color(0xFF60A5FA),
    accentSoft: Color(0xFF1B2A3E),
    successFg: Color(0xFF4ADE80),
    successBg: Color(0xFF102A1D),
    dangerFg: Color(0xFFF87171),
    dangerBg: Color(0xFF2F1517),
    warningFg: Color(0xFFFBBF24),
    warningBg: Color(0xFF2B210E),
  );

  @override
  MyanPassPalette copyWith({
    Color? sidebarBg,
    Color? canvasBg,
    Color? surface,
    Color? subtleSurface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentSoft,
    Color? successFg,
    Color? successBg,
    Color? dangerFg,
    Color? dangerBg,
    Color? warningFg,
    Color? warningBg,
  }) {
    return MyanPassPalette(
      sidebarBg: sidebarBg ?? this.sidebarBg,
      canvasBg: canvasBg ?? this.canvasBg,
      surface: surface ?? this.surface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      successFg: successFg ?? this.successFg,
      successBg: successBg ?? this.successBg,
      dangerFg: dangerFg ?? this.dangerFg,
      dangerBg: dangerBg ?? this.dangerBg,
      warningFg: warningFg ?? this.warningFg,
      warningBg: warningBg ?? this.warningBg,
    );
  }

  @override
  MyanPassPalette lerp(ThemeExtension<MyanPassPalette>? other, double t) {
    if (other is! MyanPassPalette) return this;
    return MyanPassPalette(
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
    );
  }
}

extension MyanPassThemeContext on BuildContext {
  MyanPassPalette get palette =>
      Theme.of(this).extension<MyanPassPalette>() ?? MyanPassPalette.light;
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(
        brightness: Brightness.light,
        p: MyanPassPalette.light,
        onAccent: const Color(0xFFFFFFFF),
      );

  static ThemeData get darkTheme => _build(
        brightness: Brightness.dark,
        p: MyanPassPalette.dark,
        onAccent: const Color(0xFF0F172A),
      );

  static ThemeData _build({
    required Brightness brightness,
    required MyanPassPalette p,
    required Color onAccent,
  }) {
    final cs = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: onAccent,
      secondary: p.accent,
      onSecondary: onAccent,
      error: p.dangerFg,
      onError: onAccent,
      surface: p.surface,
      onSurface: p.textPrimary,
      surfaceContainerHighest: p.subtleSurface,
      outline: p.border,
      outlineVariant: p.border,
    );

    const myanmarFontFallback = <String>[
      'Noto Sans Myanmar',
      'Myanmar Text',
      'Padauk',
      'Pyidaungsu',
      'Myanmar Sangam MN',
    ];

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: p.canvasBg,
      extensions: [p],
      textTheme: TextTheme(
        headlineSmall: TextStyle(
          fontSize: 22,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 1.45,
          fontWeight: FontWeight.w600,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        titleSmall: TextStyle(
          fontSize: 14.5,
          height: 1.45,
          fontWeight: FontWeight.w600,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        bodyLarge: TextStyle(
          fontSize: 15.5,
          height: 1.5,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        bodyMedium: TextStyle(
          fontSize: 14.5,
          height: 1.5,
          color: p.textPrimary,
          fontFamilyFallback: myanmarFontFallback,
        ),
        bodySmall: TextStyle(
          fontSize: 13,
          height: 1.45,
          color: p.textSecondary,
          fontFamilyFallback: myanmarFontFallback,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: p.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: onAccent,
          elevation: 0,
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.border, width: 1),
          elevation: 0,
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          minimumSize: const Size(0, 38),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: TextStyle(fontSize: 14, color: p.textSecondary),
        labelStyle: TextStyle(fontSize: 13.5, color: p.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.accent, width: 1.4),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.sidebarBg,
        selectedItemColor: p.accent,
        unselectedItemColor: p.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle:
            const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
    );
  }
}
