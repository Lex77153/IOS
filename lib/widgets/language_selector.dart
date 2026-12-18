import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';

// Переключатель языка: Рус / Қаз / Eng.
class LanguageSelector extends StatelessWidget {
  // true — переключатель стоит на красной шапке (экран входа),
  // тогда выбранный язык белый, а не красный.
  final bool onRed;

  const LanguageSelector({super.key, this.onRed = false});

  @override
  Widget build(BuildContext context) {
    // watch: подсвечивается выбранный язык.
    final current = context.watch<LanguageProvider>().language;

    return SegmentedButton<AppLanguage>(
      key: const Key('language_selector'),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: onRed ? Colors.white : AppColors.red,
        selectedForegroundColor: onRed ? AppColors.red : Colors.white,
        foregroundColor: onRed ? Colors.white : null,
        side: onRed ? const BorderSide(color: Colors.white) : null,
      ),
      segments: [
        for (final language in AppLanguage.values)
          ButtonSegment(
            value: language,
            label: Text(language.shortName, key: Key('lang_${language.code}')),
          ),
      ],
      selected: {current},
      // read: при нажатии только вызываем метод провайдера.
      onSelectionChanged: (selected) =>
          context.read<LanguageProvider>().setLanguage(selected.first),
    );
  }
}
