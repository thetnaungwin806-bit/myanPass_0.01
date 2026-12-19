import 'package:flutter/material.dart';

/// Theme extension providing semantic Light & Dark Myanmar Government Office
/// tokens so widgets never hardcode `Colors.white` or `Colors.black`.
@immutable
class MyanPassPalette extends ThemeExtension<MyanPassPalette> {
  const MyanPassPalette({
    required this.sidebarBg,
    required this.sidebarBorder,
    required this.sidebarText,
    required this.sidebarTextMuted,
    required this.sidebarActiveBg,
    required this.goldAccent,
    required this.goldSoftBg,
    required this.border,
    required this.subtleSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.verifiedFg,
    required this.verifiedBg,
    required this.verifiedBorder,
    required this.flaggedFg,
    required this.flaggedBg,
    required this.flaggedBorder,
    required this.pendingFg,
    required this.pendingBg,
    required this.pendingBorder,
    required this.infoFg,
    required this.infoBg,
    required this.infoBorder,
  });

  final Color sidebarBg;
  final Color sidebarBorder;
  final Color sidebarText;
  final Color sidebarTextMuted;
  final Color sidebarActiveBg;
  final Color goldAccent;
  final Color goldSoftBg;
  final Color border;
  final Color subtleSurface;
  final Color textPrimary;
  final Color textSecondary;

  final Color verifiedFg;
  final Color verifiedBg;
  final Color verifiedBorder;

  final Color flaggedFg;
  final Color flaggedBg;
  final Color flaggedBorder;

  final Color pendingFg;
  final Color pendingBg;
  final Color pendingBorder;

  final Color infoFg;
  final Color infoBg;
  final Color infoBorder;

  static const MyanPassPalette light = MyanPassPalette(
    sidebarBg: Color(0xFF162C4E),
    sidebarBorder: Color(0xFF223D66),
    sidebarText: Color(0xFFF8FAFC),
    sidebarTextMuted: Color(0xFFCBD5E1),
    sidebarActiveBg: Color(0xFF233F6B),
    goldAccent: Color(0xFFD4AF37),
    goldSoftBg: Color(0xFFFEF9E7),
    border: Color(0xFFCBD5E1),
    subtleSurface: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    verifiedFg: Color(0xFF166534),
    verifiedBg: Color(0xFFDCFCE7),
    verifiedBorder: Color(0xFFBBF7D0),
    flaggedFg: Color(0xFF991B1B),
    flaggedBg: Color(0xFFFEE2E2),
    flaggedBorder: Color(0xFFFECACA),
    pendingFg: Color(0xFF92400E),
    pendingBg: Color(0xFFFEF3C7),
    pendingBorder: Color(0xFFFDE68A),
    infoFg: Color(0xFF1E40AF),
    infoBg: Color(0xFFDBEAFE),
    infoBorder: Color(0xFFBFDBFE),
  );

  static const MyanPassPalette dark = MyanPassPalette(
    sidebarBg: Color(0xFF090E1A),
    sidebarBorder: Color(0xFF26344B),
    sidebarText: Color(0xFFF1F5F9),
    sidebarTextMuted: Color(0xFF94A3B8),
    sidebarActiveBg: Color(0xFF162238),
    goldAccent: Color(0xFFE0B84C),
    goldSoftBg: Color(0xFF2A2411),
    border: Color(0xFF26344B),
    subtleSurface: Color(0xFF1B273D),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    verifiedFg: Color(0xFF4ADE80),
    verifiedBg: Color(0xFF0C2A1A),
    verifiedBorder: Color(0xFF166534),
    flaggedFg: Color(0xFFF87171),
    flaggedBg: Color(0xFF311214),
    flaggedBorder: Color(0xFF7F1D1D),
    pendingFg: Color(0xFFFBBF24),
    pendingBg: Color(0xFF2E210A),
    pendingBorder: Color(0xFF78350F),
    infoFg: Color(0xFF60A5FA),
    infoBg: Color(0xFF11223E),
    infoBorder: Color(0xFF1E3A8A),
  );

  @override
  MyanPassPalette copyWith({
    Color? sidebarBg,
    Color? sidebarBorder,
    Color? sidebarText,
    Color? sidebarTextMuted,
    Color? sidebarActiveBg,
    Color? goldAccent,
    Color? goldSoftBg,
    Color? border,
    Color? subtleSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? verifiedFg,
    Color? verifiedBg,
    Color? verifiedBorder,
    Color? flaggedFg,
    Color? flaggedBg,
    Color? flaggedBorder,
    Color? pendingFg,
    Color? pendingBg,
    Color? pendingBorder,
    Color? infoFg,
    Color? infoBg,
    Color? infoBorder,
  }) {
    return MyanPassPalette(
      sidebarBg: sidebarBg ?? this.sidebarBg,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      sidebarText: sidebarText ?? this.sidebarText,
      sidebarTextMuted: sidebarTextMuted ?? this.sidebarTextMuted,
      sidebarActiveBg: sidebarActiveBg ?? this.sidebarActiveBg,
      goldAccent: goldAccent ?? this.goldAccent,
      goldSoftBg: goldSoftBg ?? this.goldSoftBg,
      border: border ?? this.border,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      verifiedFg: verifiedFg ?? this.verifiedFg,
      verifiedBg: verifiedBg ?? this.verifiedBg,
      verifiedBorder: verifiedBorder ?? this.verifiedBorder,
      flaggedFg: flaggedFg ?? this.flaggedFg,
      flaggedBg: flaggedBg ?? this.flaggedBg,
      flaggedBorder: flaggedBorder ?? this.flaggedBorder,
      pendingFg: pendingFg ?? this.pendingFg,
      pendingBg: pendingBg ?? this.pendingBg,
      pendingBorder: pendingBorder ?? this.pendingBorder,
      infoFg: infoFg ?? this.infoFg,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
    );
  }

  @override
  MyanPassPalette lerp(ThemeExtension<MyanPassPalette>? other, double t) {
    if (other is! MyanPassPalette) return this;
    return MyanPassPalette(
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      sidebarBorder: Color.lerp(sidebarBorder, other.sidebarBorder, t)!,
      sidebarText: Color.lerp(sidebarText, other.sidebarText, t)!,
      sidebarTextMuted:
          Color.lerp(sidebarTextMuted, other.sidebarTextMuted, t)!,
      sidebarActiveBg: Color.lerp(sidebarActiveBg, other.sidebarActiveBg, t)!,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      goldSoftBg: Color.lerp(goldSoftBg, other.goldSoftBg, t)!,
      border: Color.lerp(border, other.border, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      verifiedFg: Color.lerp(verifiedFg, other.verifiedFg, t)!,
      verifiedBg: Color.lerp(verifiedBg, other.verifiedBg, t)!,
      verifiedBorder: Color.lerp(verifiedBorder, other.verifiedBorder, t)!,
      flaggedFg: Color.lerp(flaggedFg, other.flaggedFg, t)!,
      flaggedBg: Color.lerp(flaggedBg, other.flaggedBg, t)!,
      flaggedBorder: Color.lerp(flaggedBorder, other.flaggedBorder, t)!,
      pendingFg: Color.lerp(pendingFg, other.pendingFg, t)!,
      pendingBg: Color.lerp(pendingBg, other.pendingBg, t)!,
      pendingBorder: Color.lerp(pendingBorder, other.pendingBorder, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
    );
  }
}

extension MyanPassThemeContext on BuildContext {
  MyanPassPalette get palette =>
      Theme.of(this).extension<MyanPassPalette>() ?? MyanPassPalette.light;
}

/// Official Myanmar Government Office (လဝက) Light & Dark themes.
/// Optimized for zero-lag Flutter Web rendering: flat colors, crisp 1px borders,
/// zero shadows, zero blurs, elder-friendly Burmese typography.
class AppTheme {
  AppTheme._();

  static const Color lightPrimary = Color(0xFF1B365D);
  static const Color lightAccent = Color(0xFFB8860B);
  static const Color lightScaffold = Color(0xFFF5F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkAccent = Color(0xFFE0B84C);
  static const Color darkScaffold = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF131C2E);

  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        primary: lightPrimary,
        onPrimary: const Color(0xFFFFFFFF),
        secondary: lightAccent,
        onSecondary: const Color(0xFFFFFFFF),
        scaffoldBg: lightScaffold,
        surface: lightSurface,
        appBarBg: const Color(0xFF162C4E),
        appBarFg: const Color(0xFFFFFFFF),
        palette: MyanPassPalette.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        primary: darkPrimary,
        onPrimary: const Color(0xFF090E1A),
        secondary: darkAccent,
        onSecondary: const Color(0xFF090E1A),
        scaffoldBg: darkScaffold,
        surface: darkSurface,
        appBarBg: const Color(0xFF090E1A),
        appBarFg: const Color(0xFFF1F5F9),
        palette: MyanPassPalette.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color secondary,
    required Color onSecondary,
    required Color scaffoldBg,
    required Color surface,
    required Color appBarBg,
    required Color appBarFg,
    required MyanPassPalette palette,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      error: palette.flaggedFg,
      onError: onPrimary,
      surface: surface,
      onSurface: palette.textPrimary,
      surfaceContainerHighest: palette.subtleSurface,
      outline: palette.border,
      outlineVariant: palette.border,
    );

    final textTheme = TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.45,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        height: 1.45,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        color: palette.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        height: 1.5,
        color: palette.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 13.5,
        height: 1.45,
        color: palette.textSecondary,
      ),
      labelLarge: const TextStyle(
        fontSize: 14.5,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: appBarFg,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: palette.border, width: 1),
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 42),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
        hintStyle: TextStyle(
          fontSize: 14,
          color: palette.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: palette.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: palette.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: palette.goldSoftBg,
        side: BorderSide(color: palette.border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        labelStyle: TextStyle(
          fontSize: 13,
          height: 1.35,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: palette.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: palette.sidebarBg,
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: palette.textSecondary,
        indicatorColor: palette.goldAccent,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }
}
