import 'package:flutter/material.dart';

import '../models/internship.dart';
import 'field_style.dart';

// Скруглённый квадрат с иконкой направления.
class FieldAvatar extends StatelessWidget {
  final Internship internship;
  final double size;
  final String heroTag;

  const FieldAvatar({
    super.key,
    required this.internship,
    required this.heroTag,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    // Одинаковый tag на карточке и на экране деталей даёт анимацию Hero.
    return Hero(
      tag: heroTag,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          // Полупрозрачный белый квадрат хорошо виден на красном фоне.
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          iconForField(internship.field),
          size: size * 0.55,
          color: Colors.white,
        ),
      ),
    );
  }
}
