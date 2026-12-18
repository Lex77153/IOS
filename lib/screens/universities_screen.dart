import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/internship_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/internship_card.dart';
import '../widgets/loading_view.dart';

class UniversitiesScreen extends StatelessWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InternshipProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Университеты-партнёры')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: _buildBody(context, provider),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, InternshipProvider provider) {
    if (provider.status == LoadStatus.loading) {
      return const LoadingView();
    }
    if (provider.status == LoadStatus.error) {
      return ErrorView(
        message: provider.errorMessage ?? 'Ошибка',
        onRetry: () => context.read<InternshipProvider>().load(),
      );
    }

    // Внутри раскрытого университета показываем его стажировки.
    // Берём visibleInternships (с учётом поиска и фильтра на главной):
    // отдельного геттера для полного списка в провайдере нет.
    final visible = provider.visibleInternships;
    final names = provider.universities;

    return ListView.builder(
      itemCount: names.length,
      itemBuilder: (context, index) {
        final name = names[index];
        final items = visible.where((e) => e.university == name).toList();
        return ExpansionTile(
          leading: const Icon(Icons.school),
          title: Text(name),
          subtitle: Text('Стажировок: ${provider.countForUniversity(name)}'),
          children: [
            for (final item in items) InternshipCard(internship: item),
          ],
        );
      },
    );
  }
}
