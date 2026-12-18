import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/internship_provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/error_view.dart';
import '../widgets/internship_card.dart';
import '../widgets/loading_view.dart';

class UniversitiesScreen extends StatelessWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InternshipProvider>();
    final s = context.watch<LanguageProvider>().strings;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: Text(
          s.universitiesTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _buildBody(context, provider, s),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    InternshipProvider provider,
    AppStrings s,
  ) {
    if (provider.status == LoadStatus.loading) {
      return const LoadingView();
    }
    if (provider.status == LoadStatus.error) {
      return ErrorView(
        message: s.apiError(provider.error?.type, provider.error?.statusCode),
        onRetry: () => context.read<InternshipProvider>().load(),
      );
    }

    final names = provider.universities;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: names.length,
      itemBuilder: (context, index) {
        final name = names[index];
        // Внутри раскрытого университета показываем все его стажировки.
        final items = provider.internshipsForUniversity(name);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            // Border() убирает линии, которые ExpansionTile рисует по умолчанию.
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.school, color: Colors.white),
            ),
            title: Text(name, style: AppTheme.manrope(800)),
            subtitle: Text(
              s.internshipsCount(provider.countForUniversity(name)),
              style: const TextStyle(color: AppColors.grey),
            ),
            children: [
              for (final item in items)
                InternshipCard(internship: item, heroPrefix: 'uni'),
            ],
          ),
        );
      },
    );
  }
}
