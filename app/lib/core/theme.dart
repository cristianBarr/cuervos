import 'package:flutter/material.dart';

/// Paleta azulgrana de Cuervos.
///
/// Azul y grana tomados de la identidad del club (#00325A / #D40B1E),
/// con un granate profundo para acentos.
class AppColors {
  static const azul = Color(0xFF00325A);
  static const azulClaro = Color(0xFF0A4C7D);
  static const grana = Color(0xFFD40B1E);
  static const granate = Color(0xFF7A1622);
  static const fondo = Color(0xFFF5F6F8);
  static const texto = Color(0xFF121417);
  static const textoSuave = Color(0xFF5B6472);
  static const exito = Color(0xFF1E8E3E);
  static const error = Color(0xFFC5221F);
}

class AppTheme {
  static ThemeData get light {
    final base = ColorScheme.fromSeed(seedColor: AppColors.azul);
    final scheme = base.copyWith(
      primary: AppColors.azul,
      secondary: AppColors.grana,
      surface: Colors.white,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.azul,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: AppColors.grana, width: 3)),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: Colors.white,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.azul.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.azul,
          foregroundColor: Colors.white,
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.texto,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.texto,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.texto),
        bodySmall: TextStyle(fontSize: 12, color: AppColors.textoSuave),
      ),
    );
  }
}
