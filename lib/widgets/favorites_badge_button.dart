import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../screens/favorites_screen.dart';

class FavoritesBadgeButton extends StatelessWidget {
  const FavoritesBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: число в значке обновляется сразу, как только меняется избранное
    // (в том числе на экране деталей) - это и есть синхронизация в реальном времени.
    final count = context.watch<FavoritesProvider>().count;

    return IconButton(
      key: const Key('favorites_button'),
      tooltip: 'Избранное',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FavoritesScreen()),
        );
      },
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.favorite),
      ),
    );
  }
}
