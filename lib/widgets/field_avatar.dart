import 'package:flutter/material.dart';

import '../models/internship.dart';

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

class FieldAvatar extends StatelessWidget {
  final Internship internship;
  final double radius;

  const FieldAvatar({super.key, required this.internship, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    // Одинаковый tag на списке и на экране деталей даёт анимацию Hero.
    return Hero(
      tag: 'internship-${internship.id}',
      child: CircleAvatar(
        radius: radius,
        child: Icon(iconForField(internship.field), size: radius),
      ),
    );
  }
}
