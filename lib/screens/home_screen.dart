import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/internship_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/favorites_badge_button.dart';
import '../widgets/internship_card.dart';
import '../widgets/loading_view.dart';
import 'universities_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: экран перестраивается при каждом изменении провайдеров.
    final provider = context.watch<InternshipProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('InternHub'),
        actions: [
          IconButton(
            key: const Key('universities_button'),
            tooltip: 'Университеты',
            icon: const Icon(Icons.school),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UniversitiesScreen()),
              );
            },
          ),
          const FavoritesBadgeButton(),
          IconButton(
            key: const Key('theme_button'),
            tooltip: 'Сменить тему',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            // read в onPressed: только вызываем действие, подписка не нужна.
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          // На широких экранах содержимое не растягивается больше 700.
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  key: const Key('search_field'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Поиск: профессия, компания, город...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (text) => context.read<InternshipProvider>().setQuery(text),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _formatChip(context, provider, 'Все', null),
                    _formatChip(context, provider, 'Онлайн', 'online'),
                    _formatChip(context, provider, 'Офлайн', 'offline'),
                    _formatChip(context, provider, 'Гибрид', 'hybrid'),
                  ],
                ),
              ),
              Expanded(child: _buildBody(context, provider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formatChip(
    BuildContext context,
    InternshipProvider provider,
    String label,
    String? format,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: provider.selectedFormat == format,
        onSelected: (_) => context.read<InternshipProvider>().setFormat(format),
      ),
    );
  }

  // Три состояния экрана: Loading -> Success -> Error.
  Widget _buildBody(BuildContext context, InternshipProvider provider) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: provider.errorMessage ?? 'Ошибка',
          // Retry: повторно вызываем загрузку, статус снова станет loading.
          onRetry: () => context.read<InternshipProvider>().load(),
        );
      case LoadStatus.success:
        final items = provider.visibleInternships;
        // Pull-to-Refresh: потянуть список вниз - перезагрузить данные.
        // AlwaysScrollableScrollPhysics нужен, чтобы жест работал и на коротком списке.
        return RefreshIndicator(
          onRefresh: () => context.read<InternshipProvider>().load(),
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 80),
                    Center(child: Text('Ничего не найдено')),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) =>
                      InternshipCard(internship: items[index]),
                ),
        );
    }
  }
}
