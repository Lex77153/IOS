import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/internship_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/featured_card.dart';
import '../widgets/internship_card.dart';
import '../widgets/loading_view.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // viewportFraction < 1: соседние карточки карусели выглядывают по краям.
  final _pageController = PageController(viewportFraction: 0.88);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // watch: экран перестраивается при каждом изменении провайдеров.
    final provider = context.watch<InternshipProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final isSuccess = provider.status == LoadStatus.success;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          // На широких экранах содержимое не растягивается больше 720.
          constraints: const BoxConstraints(maxWidth: 720),
          // Pull-to-Refresh: потянуть экран вниз - перезагрузить данные.
          // AlwaysScrollableScrollPhysics нужен, чтобы жест работал и на коротком списке.
          child: RefreshIndicator(
            onRefresh: () => context.read<InternshipProvider>().load(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, isDark),
                      _buildSearch(context),
                      if (isSuccess) ...[
                        const SectionHeader(title: 'Категории'),
                        _buildCategories(context, provider),
                        const SectionHeader(title: 'Популярные'),
                        _buildCarousel(provider),
                      ],
                      const SizedBox(height: 16),
                      _buildFormatChips(context, provider),
                      SectionHeader(
                        title: 'Все стажировки',
                        trailing: isSuccess
                            ? Text(
                                '${provider.visibleInternships.length}',
                                style: const TextStyle(color: AppColors.grey),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
                ..._buildBody(context, provider),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Привет, студент!',
                    style: TextStyle(color: AppColors.grey)),
                const SizedBox(height: 4),
                Text('Найди стажировку мечты', style: textTheme.headlineMedium),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            key: const Key('theme_button'),
            tooltip: 'Сменить тему',
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).cardTheme.color,
            ),
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            // read в onPressed: только вызываем действие, подписка не нужна.
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        key: const Key('search_field'),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Профессия, компания, город',
          // Большой радиус делает поле «таблеткой».
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (text) => context.read<InternshipProvider>().setQuery(text),
      ),
    );
  }

  Widget _buildCategories(BuildContext context, InternshipProvider provider) {
    final fields = provider.fields;
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: fields.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => CategoryTile(
          field: fields[index],
          selected: provider.selectedField == fields[index],
          onTap: () => context.read<InternshipProvider>().setField(fields[index]),
        ),
      ),
    );
  }

  Widget _buildCarousel(InternshipProvider provider) {
    final items = provider.featured;
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: _pageController,
        padEnds: false,
        itemCount: items.length,
        itemBuilder: (context, index) => FeaturedCard(internship: items[index]),
      ),
    );
  }

  Widget _buildFormatChips(BuildContext context, InternshipProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _formatChip(context, provider, 'Все', null),
          _formatChip(context, provider, 'Онлайн', 'online'),
          _formatChip(context, provider, 'Офлайн', 'offline'),
          _formatChip(context, provider, 'Гибрид', 'hybrid'),
        ],
      ),
    );
  }

  Widget _formatChip(
    BuildContext context,
    InternshipProvider provider,
    String label,
    String? format,
  ) {
    final selected = provider.selectedFormat == format;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        selected: selected,
        onSelected: (_) => context.read<InternshipProvider>().setFormat(format),
      ),
    );
  }

  // Три состояния экрана: Loading -> Success -> Error.
  List<Widget> _buildBody(BuildContext context, InternshipProvider provider) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const [
          SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
        ];
      case LoadStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(
              message: provider.errorMessage ?? 'Ошибка',
              // Retry: повторно вызываем загрузку, статус снова станет loading.
              onRetry: () => context.read<InternshipProvider>().load(),
            ),
          ),
        ];
      case LoadStatus.success:
        final items = provider.visibleInternships;
        if (items.isEmpty) {
          return const [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Ничего не найдено')),
              ),
            ),
          ];
        }
        return [
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) =>
                InternshipCard(internship: items[index]),
          ),
        ];
    }
  }
}
