import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'field_style.dart';

// Плитка категории: квадрат с иконкой и подпись под ним.
class CategoryTile extends StatelessWidget {
  final String field;
  final bool selected;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.field,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = selected
        ? AppColors.red
        : (isDark ? AppColors.darkSurface : AppColors.redLight);

    return SizedBox(
      width: 84,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                iconForField(field),
                size: 32,
                color: selected ? Colors.white : colorForField(field),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              field,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
