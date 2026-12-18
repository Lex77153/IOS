import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/internship_provider.dart';
import '../providers/language_provider.dart';
import '../providers/profile_provider.dart';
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
    // watch: при смене языка экран перестраивается с новыми текстами.
    final s = context.watch<LanguageProvider>().strings;

    // Светлые иконки строки состояния поверх красного блока.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Center(
        child: ConstrainedBox(
          // На широких экранах содержимое не растягивается больше 720.
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              // Красная полоса под строкой состояния: белые часы и значки
              // всегда на красном, а список прокручивается ниже неё.
              Container(
                height: MediaQuery.paddingOf(context).top,
                color: AppColors.red,
              ),
              // Pull-to-Refresh: потянуть экран вниз - перезагрузить данные.
              // AlwaysScrollableScrollPhysics нужен, чтобы жест работал и на коротком списке.
              Expanded(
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
                            if (isSuccess) ...[
                              SectionHeader(title: s.categories),
                              _buildCategories(context, provider),
                              SectionHeader(title: s.popular),
                              _buildCarousel(provider),
                            ],
                            const SizedBox(height: 16),
                            _buildFormatChips(context, provider),
                            SectionHeader(
                              title: s.allInternships,
                              trailing: isSuccess
                                  ? Text(
                                      '${provider.visibleInternships.length}',
                                      style: AppTheme.manrope(
                                        600,
                                        color: AppColors.grey,
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }

  // Красный градиентный блок под строкой состояния, снизу скруглён.
  Widget _buildHeader(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    // watch: приветствие обновится, как только в профиле появится имя.
    final name = context.watch<ProfileProvider>().profile.name;
    final s = context.watch<LanguageProvider>().strings;
    final greeting = name.isEmpty
        ? s.helloStudent
        : s.hello(name.split(' ').first);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: AppTheme.headerDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: AppTheme.manrope(600, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.homeTitle,
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                key: const Key('theme_button'),
                tooltip: s.changeTheme,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                ),
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                // read в onPressed: только вызываем действие, подписка не нужна.
                onPressed: () => context.read<ThemeProvider>().toggleTheme(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSearch(context),
        ],
      ),
    );
  }

  // Белая «таблетка» поиска на красном фоне.
  Widget _buildSearch(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    return TextField(
      key: const Key('search_field'),
      // Цвет задан явно: в тёмной теме поле остаётся белым, текст должен быть тёмным.
      style: AppTheme.manrope(600, color: AppColors.black),
      decoration: InputDecoration(
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.search, color: AppColors.red),
        hintText: s.searchHint,
        hintStyle: AppTheme.manrope(500, color: AppColors.grey),
        // Большой радиус делает поле «таблеткой».
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (text) => context.read<InternshipProvider>().setQuery(text),
    );
  }

  Widget _buildCategories(BuildContext context, InternshipProvider provider) {
    final fields = provider.fields;
    return SizedBox(
      height: 124,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: fields.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => CategoryTile(
          field: fields[index],
          selected: provider.selectedField == fields[index],
          onTap: () =>
              context.read<InternshipProvider>().setField(fields[index]),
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
    final s = context.watch<LanguageProvider>().strings;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _formatChip(context, provider, s.allFormats, null),
          for (final format in ['online', 'offline', 'hybrid'])
            _formatChip(context, provider, s.format(format), format),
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
        labelStyle: AppTheme.manrope(
          600,
          color: selected ? Colors.white : null,
        ),
        showCheckmark: false,
        selected: selected,
        onSelected: (_) => context.read<InternshipProvider>().setFormat(format),
      ),
    );
  }

  // Три состояния экрана: Loading -> Success -> Error.
  List<Widget> _buildBody(BuildContext context, InternshipProvider provider) {
    final s = context.watch<LanguageProvider>().strings;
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
              message: s.apiError(
                provider.error?.type,
                provider.error?.statusCode,
              ),
              // Retry: повторно вызываем загрузку, статус снова станет loading.
              onRetry: () => context.read<InternshipProvider>().load(),
            ),
          ),
        ];
      case LoadStatus.success:
        final items = provider.visibleInternships;
        if (items.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(s.nothingFound)),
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
