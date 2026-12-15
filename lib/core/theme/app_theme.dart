import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData dark() {
    const bg = Color(0xFF090D12);
    const surface = Color(0xFF121923);
    const primary = Color(0xFF00D1B2);
    const secondary = Color(0xFF5BC0FF);

    const colorScheme = ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: Color(0xFFFF5D73),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: bg,
      cardBorder: Colors.white12,
      inputFill: const Color(0xFF18222F),
      appBarFg: Colors.white,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.3),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.2),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
      ),
      dividerColor: Colors.white12,
    );
  }

  static ThemeData light() {
    const bg = Color(0xFFF3F6FA);
    const surface = Color(0xFFFFFFFF);
    const primary = Color(0xFF00A892);
    const secondary = Color(0xFF0284C7);

    const colorScheme = ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: Color(0xFFE53935),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: bg,
      cardBorder: Colors.black12,
      inputFill: const Color(0xFFE5ECF4),
      appBarFg: const Color(0xFF0F172A),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.3, color: Color(0xFF0F172A)),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.2, color: Color(0xFF0F172A)),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
        bodyMedium: TextStyle(color: Color(0xFF1E293B)),
      ),
      dividerColor: Colors.black12,
    );
  }

  static ThemeData banana() {
    const bg = Color(0xFFFEFCE8);
    const surface = Color(0xFFFFFBEB);
    const primary = Color(0xFFEAB308);
    const secondary = Color(0xFFD97706);

    const colorScheme = ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: surface,
      onPrimary: Color(0xFF422006),
      error: Color(0xFFE11D48),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: bg,
      cardBorder: const Color(0xFFFDE047),
      inputFill: const Color(0xFFFEF08A),
      appBarFg: const Color(0xFF422006),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.3, color: Color(0xFF422006)),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.2, color: Color(0xFF422006)),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF422006)),
        bodyMedium: TextStyle(color: Color(0xFF713F12)),
      ),
      dividerColor: const Color(0xFFFDE047),
    );
  }

  static ThemeData oled() {
    const bg = Color(0xFF000000);
    const surface = Color(0xFF0A0A0D);
    const primary = Color(0xFF00D1B2);
    const secondary = Color(0xFF38BDF8);

    const colorScheme = ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: Color(0xFFEF5350),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: bg,
      cardBorder: Colors.white12,
      inputFill: const Color(0xFF141418),
      appBarFg: Colors.white,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.3, color: Colors.white),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.2, color: Colors.white),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
      dividerColor: Colors.white12,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required Color cardBorder,
    required Color inputFill,
    required Color appBarFg,
    required TextTheme textTheme,
    required Color dividerColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: appBarFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.18),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dividerColor: dividerColor,
    );
  }
}
