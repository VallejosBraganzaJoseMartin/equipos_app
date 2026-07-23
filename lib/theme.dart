import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta de marca "atlética": rojo de equipo + dorado de campeonato.
///
/// Se exponen como constantes para poder usar el dorado como acento explícito
/// (por ejemplo, el badge del dorsal), además de inyectarlo en el ColorScheme.
class AppColors {
  AppColors._();

  /// Rojo primario de la marca.
  static const Color brand = Color(0xFFDC2626);

  /// Dorado de acento (badges, detalles destacados).
  static const Color gold = Color(0xFFFCD34D);

  /// Texto/íconos sobre el dorado (alto contraste en claro y oscuro).
  static const Color onGold = Color(0xFF3A2E00);
}

/// Tema centralizado de la app. Un único lugar para color y tipografía,
/// con soporte completo de modo claro y oscuro.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    // Esquema vibrante generado a partir del rojo de marca; el dorado entra
    // como color "tertiary" para que los acentos sean semánticos.
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    ).copyWith(
      tertiary: AppColors.onGold,
      onTertiary: AppColors.gold,
      tertiaryContainer: AppColors.gold,
      onTertiaryContainer: AppColors.onGold,
    );

    final base = ThemeData(colorScheme: scheme, useMaterial3: true);

    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      // AppBar consistente en TODAS las pantallas (antes variaba por página).
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surfaceTint,
        elevation: 0,
        scrolledUnderElevation: 3,
        centerTitle: false,
        titleTextStyle: GoogleFonts.barlowCondensed(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }

  /// Barlow para el cuerpo; Barlow Condensed (más "deportivo") para títulos.
  static TextTheme _textTheme(TextTheme base) {
    final body = GoogleFonts.barlowTextTheme(base);

    TextStyle? cond(TextStyle? s, {FontWeight weight = FontWeight.w700}) =>
        GoogleFonts.barlowCondensed(
          textStyle: s,
          fontWeight: weight,
          letterSpacing: 0.2,
        );

    return body.copyWith(
      displayLarge: cond(body.displayLarge),
      displayMedium: cond(body.displayMedium),
      displaySmall: cond(body.displaySmall),
      headlineLarge: cond(body.headlineLarge),
      headlineMedium: cond(body.headlineMedium),
      headlineSmall: cond(body.headlineSmall),
      titleLarge: cond(body.titleLarge),
      titleMedium: cond(body.titleMedium, weight: FontWeight.w600),
    );
  }
}
