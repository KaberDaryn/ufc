import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ufc_app/data/models/content_models.dart';

class UfcTheme {
  static const Color black = Color(0xFF0B0B0B);
  static const Color surface = Color(0xFF121212);
  static const Color offWhite = Color(0xFFF5F5F5);
  static const Color rail = Color(0xFF17181D);
  static const Color border = Color(0xFF2E2E2E);

  static ThemeData dark(AppAccent accent) {
    final accentColor = accent.color;
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: black,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: Brightness.dark,
        primary: accentColor,
        surface: surface,
      ),
      textTheme: _textTheme(base.textTheme, Brightness.dark),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: black,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.teko(
          color: black,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF111111),
        indicatorColor: accentColor.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.barlowCondensed(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 0.6,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: const BorderSide(color: border),
        selectedColor: accentColor,
        backgroundColor: rail,
        labelStyle: GoogleFonts.barlowCondensed(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: border),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerColor: border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.3),
        ),
      ),
    );
  }

  static ThemeData light(AppAccent accent) {
    final accentColor = accent.color;
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF2F2F2),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: Brightness.light,
        primary: accentColor,
        surface: Colors.white,
      ),
      textTheme: _textTheme(base.textTheme, Brightness.light),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: black,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.teko(
          color: black,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: black,
        indicatorColor: accentColor.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.barlowCondensed(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 0.6,
            color: Colors.white,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: const BorderSide(color: Color(0xFFD8D8D8)),
        selectedColor: accentColor.withValues(alpha: 0.12),
        backgroundColor: Colors.white,
        labelStyle: GoogleFonts.barlowCondensed(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE4E4E4)),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD8D8D8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD8D8D8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.3),
        ),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, Brightness brightness) {
    final bodyColor = brightness == Brightness.dark ? offWhite : black;
    return base.copyWith(
      displayLarge: GoogleFonts.teko(
        fontSize: 46,
        height: 0.95,
        letterSpacing: 1.8,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      displayMedium: GoogleFonts.teko(
        fontSize: 32,
        height: 0.95,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      headlineLarge: GoogleFonts.teko(
        fontSize: 25,
        height: 1,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      headlineMedium: GoogleFonts.teko(
        fontSize: 20,
        height: 1,
        letterSpacing: 1,
        fontWeight: FontWeight.w700,
        color: bodyColor,
      ),
      titleLarge: GoogleFonts.barlowCondensed(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: bodyColor,
      ),
      titleMedium: GoogleFonts.barlowCondensed(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: bodyColor,
      ),
      bodyLarge: GoogleFonts.barlowCondensed(
        fontSize: 18,
        height: 1.35,
        color: bodyColor,
      ),
      bodyMedium: GoogleFonts.barlowCondensed(
        fontSize: 16,
        height: 1.35,
        color: bodyColor,
      ),
      bodySmall: GoogleFonts.barlowCondensed(
        fontSize: 13,
        height: 1.25,
        letterSpacing: 0.2,
        color: bodyColor.withValues(alpha: 0.82),
      ),
      labelLarge: GoogleFonts.barlowCondensed(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: bodyColor,
      ),
    );
  }
}

class UfcSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
}

// Re-export so screens can import from one place
// (also defined in app_shell_screen.dart for the shell itself)
class UfcBreakpoints {
  static const double compact = 600;
  static const double expanded = 1200;

  static bool isPhone(double width) => width < compact;
  static bool isTablet(double width) => width >= compact && width < expanded;
  static bool isDesktop(double width) => width >= expanded;

  static T responsive<T>(
    BuildContext context, {
    required T phone,
    T? tablet,
    T? desktop,
  }) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= expanded) return desktop ?? tablet ?? phone;
    if (w >= compact) return tablet ?? phone;
    return phone;
  }
}
