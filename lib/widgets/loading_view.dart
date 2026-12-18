import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Состояние 1: загрузка.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.red),
            const SizedBox(height: 16),
            Text('Загружаем стажировки...', style: AppTheme.manrope(700)),
          ],
        ),
      ),
    );
  }
}
