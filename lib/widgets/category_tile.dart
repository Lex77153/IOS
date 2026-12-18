import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'field_style.dart';
import '../providers/language_provider.dart';

import 'package:provider/provider.dart';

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
    // Обычная плитка белая с тенью, выбранная — красная.
    final s = context.watch<LanguageProvider>().strings;
    final background = selected
        ? AppColors.red
        : Theme.of(context).cardTheme.color;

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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                iconForField(field),
                size: 32,
                color: selected ? Colors.white : AppColors.red,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.field(field),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.manrope(selected ? 800 : 600, size: 13),
            ),
          ],
        ),
      ),
    );
  }
}
