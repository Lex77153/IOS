import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Иконка по направлению стажировки.
IconData iconForField(String field) {
  switch (field) {
    case 'IT':
      return Icons.computer;
    case 'Дизайн':
      return Icons.brush;
    case 'Маркетинг':
      return Icons.campaign;
    case 'Финансы':
      return Icons.account_balance;
    case 'Аналитика':
      return Icons.insights;
    default:
      return Icons.work;
  }
}

// Цвет направления: оттенки красного, чтобы всё выглядело в одном стиле.
Color colorForField(String field) {
  switch (field) {
    case 'IT':
      return AppColors.red;
    case 'Дизайн':
      return const Color(0xFFE8475A);
    case 'Маркетинг':
      return const Color(0xFFB0001A);
    case 'Финансы':
      return const Color(0xFF7A0012);
    case 'Аналитика':
      return const Color(0xFFFF6B6B);
    default:
      return AppColors.redDark;
  }
}

// Градиент для баннеров: от цвета направления к более тёмному оттенку.
LinearGradient gradientForField(String field) {
  final color = colorForField(field);
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [color, Color.lerp(color, Colors.black, 0.35)!],
  );
}
