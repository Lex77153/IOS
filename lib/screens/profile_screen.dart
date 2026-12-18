import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/student_profile.dart';
import '../providers/auth_provider.dart';
import '../providers/internship_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/internship_card.dart';
import '../widgets/section_header.dart';
import 'edit_profile_screen.dart';

// Вкладка «Профиль»: данные студента, навыки и подходящие стажировки.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Контроллер хранит текст поля «Новый навык».
  final _skillController = TextEditingController();

  @override
  void dispose() {
    // Контроллер нужно освобождать, иначе он останется в памяти.
    _skillController.dispose();
    super.dispose();
  }

  void _addSkill() {
    final text = _skillController.text;
    final added = context.read<ProfileProvider>().addSkill(text);
    if (added) {
      _skillController.clear();
    } else if (text.trim().isNotEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Такой навык уже есть')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // watch: экран обновляется при любом изменении профиля.
    final profileProvider = context.watch<ProfileProvider>();
    final profile = profileProvider.profile;
    final matching = profileProvider.matchingInternships(
      context.watch<InternshipProvider>().allInternships,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              // Красная полоса под строкой состояния (как на главной).
              Container(
                height: MediaQuery.paddingOf(context).top,
                color: AppColors.red,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: FilledButton.icon(
                        key: const Key('edit_profile_button'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.edit),
                        label: const Text('Редактировать профиль'),
                      ),
                    ),
                    _InfoCard(
                      title: 'О себе',
                      child: profile.about.isEmpty
                          ? const _Hint('Расскажите о себе')
                          : Text(profile.about),
                    ),
                    _InfoCard(
                      title: 'Навыки',
                      child: _buildSkills(context, profile.skills),
                    ),
                    _InfoCard(
                      title: 'Контакты',
                      child: _buildContacts(profile),
                    ),
                    SectionHeader(
                      title: 'Подходят по навыкам',
                      trailing: profile.skills.isEmpty
                          ? null
                          : Text(
                              '${matching.length}',
                              style: AppTheme.manrope(
                                600,
                                color: AppColors.grey,
                              ),
                            ),
                    ),
                    if (profile.skills.isEmpty)
                      const _InfoCard(
                        title: null,
                        child: _Hint(
                          'Добавьте навыки, и мы подберём стажировки',
                        ),
                      )
                    else
                      for (final item in matching)
                        InternshipCard(internship: item, heroPrefix: 'profile'),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Красная шапка: аватар аккаунта, имя, университет, курс и кнопка выхода.
  Widget _buildHeader(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final account = context.watch<AuthProvider>().account;
    final textTheme = Theme.of(context).textTheme;
    // Показываем только заполненные части: "SDU · 3 курс".
    final subtitle = [
      profile.university,
      profile.course,
    ].where((e) => e.isNotEmpty).join(' · ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 28),
      decoration: AppTheme.headerDecoration,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              key: const Key('logout_button'),
              tooltip: 'Выйти из аккаунта',
              color: Colors.white,
              // read в обработчике: только вызываем действие.
              onPressed: () => context.read<AuthProvider>().logout(),
              icon: const Icon(Icons.logout),
            ),
          ),
          // У каждого аккаунта своя иконка и цвет аватара.
          CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white,
            child: Icon(
              account?.icon ?? Icons.person,
              size: 44,
              color: account?.color ?? AppColors.red,
            ),
          ),
          if (account != null) ...[
            const SizedBox(height: 10),
            Text(
              '@${account.id}',
              style: AppTheme.manrope(700, color: Colors.white70),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            profile.isEmpty ? 'Ваш профиль' : profile.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTheme.manrope(600, color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSkills(BuildContext context, List<String> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Wrap переносит чипы на новую строку, если они не помещаются.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final skill in skills)
              InputChip(
                label: Text(skill),
                // Серый фон, чтобы чип был виден на белой карточке.
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                // read в обработчике: только вызываем действие.
                onDeleted: () =>
                    context.read<ProfileProvider>().removeSkill(skill),
              ),
          ],
        ),
        if (skills.isNotEmpty) const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('skill_field'),
                controller: _skillController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addSkill(),
                decoration: InputDecoration(
                  hintText: 'Новый навык, например Flutter',
                  // Серая заливка поля внутри белой карточки.
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              key: const Key('add_skill_button'),
              tooltip: 'Добавить навык',
              onPressed: _addSkill,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContacts(StudentProfile profile) {
    if (profile.email.isEmpty && profile.telegram.isEmpty) {
      return const _Hint('Добавьте email или Telegram');
    }
    return Column(
      children: [
        if (profile.email.isNotEmpty)
          _ContactRow(icon: Icons.email_outlined, text: profile.email),
        if (profile.telegram.isNotEmpty)
          _ContactRow(icon: Icons.send_outlined, text: profile.telegram),
      ],
    );
  }
}

// Белая карточка с заголовком и содержимым.
class _InfoCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(title!, style: AppTheme.manrope(800, size: 17)),
                const SizedBox(height: 10),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

// Серая подсказка, когда поле ещё не заполнено.
class _Hint extends StatelessWidget {
  final String text;

  const _Hint(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTheme.manrope(500, color: AppColors.grey));
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppColors.red, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
