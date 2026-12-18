import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/internship.dart';
import '../providers/favorites_provider.dart';
import '../widgets/field_avatar.dart';

class DetailsScreen extends StatelessWidget {
  final Internship internship;

  const DetailsScreen({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    // watch: иконка сердечка обновляется после нажатия.
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(internship.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Стажировка'),
        actions: [
          IconButton(
            key: const Key('details_favorite_button'),
            tooltip: 'В избранное',
            // read: разовое действие. Провайдер общий, поэтому значок
            // на главном экране обновится сразу.
            onPressed: () => context.read<FavoritesProvider>().toggle(internship),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: FieldAvatar(internship: internship, radius: 40)),
                  const SizedBox(height: 16),
                  Text(
                    internship.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(internship.company, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Chip(avatar: const Icon(Icons.school, size: 18), label: Text(internship.university)),
                      Chip(avatar: const Icon(Icons.location_city, size: 18), label: Text(internship.city)),
                      Chip(avatar: const Icon(Icons.public, size: 18), label: Text(internship.formatLabel)),
                      Chip(label: Text('${internship.durationWeeks} недель')),
                      Chip(label: Text('Мест: ${internship.spots}')),
                      Chip(label: Text('Рейтинг: ${internship.rating}')),
                      Chip(label: Text('Дедлайн: ${internship.deadline}')),
                      const Chip(label: Text('Бесплатная стажировка')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Описание', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(internship.description),
                  const SizedBox(height: 16),
                  Text('Навыки', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final skill in internship.skills) Chip(label: Text(skill)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('apply_button'),
                      onPressed: () => _showApplyDialog(context),
                      child: const Text('Откликнуться'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Демонстрационное окно: заявка никуда не отправляется.
  void _showApplyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Заявка отправлена'),
        content: Text('Университет ${internship.university} свяжется с вами.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
