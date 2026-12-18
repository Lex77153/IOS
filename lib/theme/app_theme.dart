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
  // Manrope — переменный шрифт: толщину задаём через ось 'wght'.
  static TextStyle manrope(double weight, {double? size, Color? color}) =>
      TextStyle(
        fontFamily: 'Manrope',
        fontSize: size,
        color: color,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [FontVariation('wght', weight)],
      );

  // Копия готового стиля темы с другой толщиной Manrope.
  static TextStyle? _weight(TextStyle? style, double weight) => style?.copyWith(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight)],
  );

  // Unbounded — широкий шрифт, поэтому размеры скромные.
  static TextStyle? _unbounded(TextStyle? style, double weight, double size) =>
      style?.copyWith(
        fontFamily: 'Unbounded',
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontSize: size,
      );

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.white;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Manrope',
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
        titleTextStyle: _unbounded(
          base.textTheme.titleLarge,
          700,
          18,
        )?.copyWith(color: base.colorScheme.onSurface),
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
          textStyle: manrope(700, size: 16),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: surface,
        selectedColor: AppColors.red,
        labelStyle: manrope(600, color: base.colorScheme.onSurface),
        secondaryLabelStyle: manrope(600, color: AppColors.white),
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
        // Заголовки — Unbounded, всё остальное — Manrope.
        displayLarge: _unbounded(base.textTheme.displayLarge, 700, 40),
        displayMedium: _unbounded(base.textTheme.displayMedium, 700, 34),
        displaySmall: _unbounded(base.textTheme.displaySmall, 700, 30),
        headlineLarge: _unbounded(base.textTheme.headlineLarge, 700, 28),
        headlineMedium: _unbounded(base.textTheme.headlineMedium, 700, 26),
        headlineSmall: _unbounded(base.textTheme.headlineSmall, 600, 22),
        titleLarge: _unbounded(base.textTheme.titleLarge, 600, 18),
        titleMedium: _weight(base.textTheme.titleMedium, 700),
        titleSmall: _weight(base.textTheme.titleSmall, 700),
        bodyLarge: _weight(base.textTheme.bodyLarge, 500),
        bodyMedium: _weight(base.textTheme.bodyMedium, 500),
        bodySmall: _weight(base.textTheme.bodySmall, 500),
        labelLarge: _weight(base.textTheme.labelLarge, 600),
        labelMedium: _weight(base.textTheme.labelMedium, 600),
        labelSmall: _weight(base.textTheme.labelSmall, 600),
      ),
    );
  }
}
