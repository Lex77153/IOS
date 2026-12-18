import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/internship.dart';
import '../providers/favorites_provider.dart';
import '../screens/details_screen.dart';
import 'field_avatar.dart';

class InternshipCard extends StatelessWidget {
  final Internship internship;

  const InternshipCard({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    // watch в build: карточка перерисовывается, когда меняется избранное.
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(internship.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailsScreen(internship: internship),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldAvatar(internship: internship),
              const SizedBox(width: 12),
              // Expanded: текст занимает всё оставшееся место и переносится,
              // поэтому на узком экране нет overflow.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      internship.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      internship.company,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      internship.university,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    // Wrap переносит метки на следующую строку, если не влезают.
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Tag(text: internship.formatLabel),
                        _Tag(text: internship.city),
                        _Tag(text: '${internship.durationWeeks} нед.'),
                        _Tag(text: '★ ${internship.rating}'),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'В избранное',
                // read в onPressed: нам нужно только вызвать действие один раз,
                // подписываться на изменения внутри обработчика не нужно.
                onPressed: () => context.read<FavoritesProvider>().toggle(internship),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Небольшая метка для карточки.
class _Tag extends StatelessWidget {
  final String text;

  const _Tag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
