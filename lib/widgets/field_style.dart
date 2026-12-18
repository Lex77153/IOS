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

// Один красный градиент для всех карточек: от фирменного красного к тёмному.
// Одинаковый цвет у всех направлений — карточки не сливаются с фоном.
const LinearGradient cardGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.red, AppColors.redDark],
);
