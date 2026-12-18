import 'package:flutter/material.dart';

// Фирменные цвета университета: красный и белый.
class AppColors {
  static const red = Color(0xFFD6001C);
  static const redDark = Color(0xFFA30015);
  static const redLight = Color(0xFFFFE8EB);
  static const black = Color(0xFF1A1A1A);
  static const grey = Color(0xFF8A8A8E);
  static const surface = Color(0xFFF4F4F6);
  static const white = Colors.white;
  static const darkBackground = Color(0xFF121214);
  static const darkSurface = Color(0xFF1E1E22);
}

// Светлая и тёмная темы собираются одним методом, отличаются только цвета.
class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.white;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.red,
        primary: AppColors.red,
        brightness: brightness,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: base.colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: AppColors.white,
          minimumSize: const Size(64, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: surface,
        selectedColor: AppColors.red,
        labelStyle: TextStyle(color: base.colorScheme.onSurface),
        secondaryLabelStyle: const TextStyle(color: AppColors.white),
        checkmarkColor: AppColors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: background,
        indicatorColor: isDark
            ? AppColors.red.withValues(alpha: 0.4)
            : AppColors.redLight,
        // Выбранная вкладка — красная иконка, остальные — серые.
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: isDark ? Colors.white : AppColors.red);
          }
          return const IconThemeData(color: AppColors.grey);
        }),
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
