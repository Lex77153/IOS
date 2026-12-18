import 'package:flutter/material.dart';

import '../models/internship.dart';
import '../screens/details_screen.dart';
import '../theme/app_theme.dart';
import 'field_style.dart';

// Большая карточка для карусели. Без Hero: на экране уже есть такой же
// список, а одинаковые теги Hero на одном экране недопустимы.
class FeaturedCard extends StatelessWidget {
  final Internship internship;

  const FeaturedCard({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(gradient: cardGradient),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailsScreen(
                    internship: internship,
                    heroTag: 'featured-${internship.id}',
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Icon(
                    iconForField(internship.field),
                    size: 110,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '★ ${internship.rating}',
                          style: AppTheme.manrope(
                            700,
                            size: 13,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        internship.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.manrope(
                          800,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        internship.company,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
