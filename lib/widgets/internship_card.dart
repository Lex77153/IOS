import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/internship.dart';
import '../providers/favorites_provider.dart';
import '../providers/language_provider.dart';
import '../screens/details_screen.dart';
import '../theme/app_theme.dart';
import 'field_avatar.dart';
import 'field_style.dart';

// Вертикальная карточка: цветной баннер сверху, текст снизу.
class InternshipCard extends StatelessWidget {
  final Internship internship;
  // Вкладки живут одновременно, поэтому у каждой свой префикс: теги Hero
  // на одном экране не должны повторяться.
  final String heroPrefix;

  const InternshipCard({
    super.key,
    required this.internship,
    this.heroPrefix = 'home',
  });

  @override
  Widget build(BuildContext context) {
    // watch в build: карточка перерисовывается, когда меняется избранное.
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(
      internship.id,
    );
    final s = context.watch<LanguageProvider>().strings;
    final grey = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.grey, fontSize: 13);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailsScreen(
                internship: internship,
                heroTag: '$heroPrefix-${internship.id}',
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Баннер: градиент, большая иконка справа, метка и сердечко.
            Container(
              height: 110,
              decoration: const BoxDecoration(gradient: cardGradient),
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: Icon(
                      iconForField(internship.field),
                      size: 100,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        s.free,
                        style: AppTheme.manrope(
                          700,
                          size: 12,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: FieldAvatar(
                      internship: internship,
                      heroTag: '$heroPrefix-${internship.id}',
                      size: 44,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: IconButton(
                        tooltip: s.addToFavorites,
                        padding: EdgeInsets.zero,
                        // read в onPressed: нам нужно только вызвать действие один раз,
                        // подписываться на изменения внутри обработчика не нужно.
                        onPressed: () => context
                            .read<FavoritesProvider>()
                            .toggle(internship),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 22,
                          color: isFavorite ? AppColors.red : AppColors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    internship.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.manrope(800, size: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${internship.company} · ${internship.university}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: grey,
                  ),
                  const SizedBox(height: 8),
                  // Wrap переносит метки на следующую строку, если не влезают.
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        '★ ${internship.rating}',
                        style: AppTheme.manrope(
                          800,
                          size: 13,
                          color: AppColors.red,
                        ),
                      ),
                      Text(s.format(internship.format), style: grey),
                      Text(internship.city, style: grey),
                      Text(s.weeks(internship.durationWeeks), style: grey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
