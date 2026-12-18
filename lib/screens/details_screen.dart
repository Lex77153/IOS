import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/internship.dart';
import '../providers/favorites_provider.dart';
import '../providers/language_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/field_avatar.dart';

class DetailsScreen extends StatelessWidget {
  final Internship internship;
  final String heroTag;

  const DetailsScreen({
    super.key,
    required this.internship,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    // watch: иконка сердечка обновляется после нажатия.
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(
      internship.id,
    );
    // Единый фирменный красный для шапки всех стажировок.
    const color = AppColors.red;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final textTheme = Theme.of(context).textTheme;
    final s = context.watch<LanguageProvider>().strings;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: color,
            foregroundColor: Colors.white,
            actions: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  key: const Key('details_favorite_button'),
                  tooltip: s.addToFavorites,
                  // read: разовое действие. Провайдер общий, поэтому значок
                  // на главном экране обновится сразу.
                  onPressed: () =>
                      context.read<FavoritesProvider>().toggle(internship),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.red : AppColors.black,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.lerp(color, Colors.black, 0.3)!, color],
                  ),
                ),
                child: Center(
                  child: FieldAvatar(
                    internship: internship,
                    heroTag: heroTag,
                    size: 96,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            // Цветная подложка + белый контейнер со скруглёнными верхними углами.
            child: Container(
              color: color,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(internship.title, style: textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          internship.company,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Сетка 2x2: Expanded делит ширину строки поровну,
                        // поэтому плитки занимают всю ширину на любом экране.
                        Row(
                          children: [
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.public,
                                label: s.formatLabel,
                                value: s.format(internship.format),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.location_city,
                                label: s.city,
                                value: internship.city,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.schedule,
                                label: s.duration,
                                value: s.weeks(internship.durationWeeks),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.people,
                                label: s.spots,
                                value: '${internship.spots}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Pill(
                              icon: Icons.school,
                              text: internship.university,
                            ),
                            _Pill(
                              icon: Icons.star,
                              text: '${internship.rating}',
                            ),
                            _Pill(
                              icon: Icons.check_circle,
                              text: s.freeInternship,
                              highlighted: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(s.description, style: textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(internship.description),
                        const SizedBox(height: 24),
                        Text(s.skills, style: textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final skill in internship.skills)
                              Chip(label: Text(skill)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          s.deadline(internship.deadline),
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // Кнопка всегда видна внизу экрана.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('apply_button'),
                  onPressed: () => _showApplyDialog(context),
                  child: Text(s.apply),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Демонстрационное окно: заявка никуда не отправляется.
  void _showApplyDialog(BuildContext context) {
    // read в обработчике: берём профиль один раз, подписка не нужна.
    final profile = context.read<ProfileProvider>().profile;
    final hasProfile = !profile.isEmpty;
    final s = context.read<LanguageProvider>().strings;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(hasProfile ? s.applicationSent : s.fillProfileTitle),
        content: Text(
          hasProfile
              ? s.applicationText(profile.name, internship.university)
              : s.fillProfileText,
        ),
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

// Плитка с одним фактом: иконка, подпись и значение.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.red),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.manrope(800),
          ),
        ],
      ),
    );
  }
}

// Овальная метка с иконкой.
class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlighted;

  const _Pill({
    required this.icon,
    required this.text,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.red.withValues(alpha: 0.12)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.red),
          const SizedBox(width: 6),
          // Flexible: длинное название обрезается, а не вылезает за экран.
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.manrope(600),
            ),
          ),
        ],
      ),
    );
  }
}
