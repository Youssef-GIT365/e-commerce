import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VeloraColors {
  VeloraColors._();

  // Light palette
  static const Color lightPrimary = Color(0xFF1C1917);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSecondary = Color(0xFF44403C);
  static const Color lightAccent = Color(0xFFA16207);
  static const Color lightBackground = Color(0xFFFAFAF9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF5F5F4);
  static const Color lightTextPrimary = Color(0xFF0C0A09);
  static const Color lightTextSecondary = Color(0xFF57534E);
  static const Color lightBorder = Color(0xFFE7E5E4);
  static const Color lightSuccess = Color(0xFF15803D);
  static const Color lightError = Color(0xFFDC2626);
  static const Color lightWarning = Color(0xFFB45309);

  // Dark palette
  static const Color darkPrimary = Color(0xFFFAFAF9);
  static const Color darkOnPrimary = Color(0xFF0C0A09);
  static const Color darkSecondary = Color(0xFFA8A29E);
  static const Color darkAccent = Color(0xFFD4A017);
  static const Color darkBackground = Color(0xFF0C0A09);
  static const Color darkSurface = Color(0xFF171412);
  static const Color darkSurfaceVariant = Color(0xFF24201D);
  static const Color darkTextPrimary = Color(0xFFFAFAF9);
  static const Color darkTextSecondary = Color(0xFFA8A29E);
  static const Color darkBorder = Color(0xFF2E2925);
  static const Color darkSuccess = Color(0xFF22C55E);
  static const Color darkError = Color(0xFFEF4444);
  static const Color darkWarning = Color(0xFFF59E0B);
}

class VeloraThemeExtension extends ThemeExtension<VeloraThemeExtension> {
  final Color accent;
  final Color onAccent;
  final Color surfaceVariant;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color glassBg;

  const VeloraThemeExtension({
    required this.accent,
    required this.onAccent,
    required this.surfaceVariant,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.glassBg,
  });

  static const light = VeloraThemeExtension(
    accent: VeloraColors.lightAccent,
    onAccent: Colors.white,
    surfaceVariant: VeloraColors.lightSurfaceVariant,
    textSecondary: VeloraColors.lightTextSecondary,
    border: VeloraColors.lightBorder,
    success: VeloraColors.lightSuccess,
    warning: VeloraColors.lightWarning,
    glassBg: Color(0xD9FFFFFF),
  );

  static const dark = VeloraThemeExtension(
    accent: VeloraColors.darkAccent,
    onAccent: VeloraColors.darkOnPrimary,
    surfaceVariant: VeloraColors.darkSurfaceVariant,
    textSecondary: VeloraColors.darkTextSecondary,
    border: VeloraColors.darkBorder,
    success: VeloraColors.darkSuccess,
    warning: VeloraColors.darkWarning,
    glassBg: Color(0xD9171412),
  );

  @override
  VeloraThemeExtension copyWith({
    Color? accent,
    Color? onAccent,
    Color? surfaceVariant,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? glassBg,
  }) {
    return VeloraThemeExtension(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      glassBg: glassBg ?? this.glassBg,
    );
  }

  @override
  VeloraThemeExtension lerp(
    covariant ThemeExtension<VeloraThemeExtension>? other,
    double t,
  ) {
    if (other is! VeloraThemeExtension) return this;
    return VeloraThemeExtension(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      glassBg: Color.lerp(glassBg, other.glassBg, t)!,
    );
  }
}

extension VeloraThemeContext on BuildContext {
  VeloraThemeExtension get velora =>
      Theme.of(this).extension<VeloraThemeExtension>() ??
      VeloraThemeExtension.light;
}

class AppTheme {
  AppTheme._();

  static TextTheme _buildTextTheme(
    TextTheme base,
    Color primary,
    Color secondary,
    bool isArabic,
  ) {
    if (isArabic) {
      return GoogleFonts.cairoTextTheme(base).apply(
        bodyColor: primary,
        displayColor: primary,
      );
    }

    final body = GoogleFonts.montserratTextTheme(base).apply(
      bodyColor: primary,
      displayColor: primary,
    );
    return body.copyWith(
      displayLarge: GoogleFonts.cormorant(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      displayMedium: GoogleFonts.cormorant(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      headlineMedium: GoogleFonts.cormorant(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: GoogleFonts.cormorant(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      bodySmall: body.bodySmall?.copyWith(color: secondary),
    );
  }

  static ThemeData light({bool isArabic = false}) {
    const colorScheme = ColorScheme.light(
      primary: VeloraColors.lightPrimary,
      onPrimary: VeloraColors.lightOnPrimary,
      secondary: VeloraColors.lightAccent,
      onSecondary: Colors.white,
      surface: VeloraColors.lightSurface,
      onSurface: VeloraColors.lightTextPrimary,
      error: VeloraColors.lightError,
      onError: Colors.white,
      outline: VeloraColors.lightBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: VeloraColors.lightBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        VeloraColors.lightTextPrimary,
        VeloraColors.lightTextSecondary,
        isArabic,
      ),
      extensions: const [VeloraThemeExtension.light],
      appBarTheme: const AppBarTheme(
        backgroundColor: VeloraColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: VeloraColors.lightTextPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: VeloraColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: VeloraColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VeloraColors.lightSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: VeloraColors.lightAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.lightError),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VeloraColors.lightPrimary,
          foregroundColor: VeloraColors.lightOnPrimary,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  static ThemeData dark({bool isArabic = false}) {
    const colorScheme = ColorScheme.dark(
      primary: VeloraColors.darkPrimary,
      onPrimary: VeloraColors.darkOnPrimary,
      secondary: VeloraColors.darkAccent,
      onSecondary: VeloraColors.darkOnPrimary,
      surface: VeloraColors.darkSurface,
      onSurface: VeloraColors.darkTextPrimary,
      error: VeloraColors.darkError,
      onError: Colors.white,
      outline: VeloraColors.darkBorder,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: VeloraColors.darkBackground,
    );

    return base.copyWith(
      textTheme: _buildTextTheme(
        base.textTheme,
        VeloraColors.darkTextPrimary,
        VeloraColors.darkTextSecondary,
        isArabic,
      ),
      extensions: const [VeloraThemeExtension.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: VeloraColors.darkBackground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: VeloraColors.darkTextPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: VeloraColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: VeloraColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VeloraColors.darkSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: VeloraColors.darkAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: VeloraColors.darkError),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VeloraColors.darkPrimary,
          foregroundColor: VeloraColors.darkOnPrimary,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
