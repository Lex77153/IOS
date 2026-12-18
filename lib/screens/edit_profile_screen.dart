import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../providers/profile_provider.dart';

// Форма редактирования профиля с проверкой полей.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Ключ формы нужен, чтобы вызвать validate() по нажатию на «Сохранить».
  final _formKey = GlobalKey<FormState>();

  // По одному контроллеру на каждое поле: в них лежит вводимый текст.
  late final TextEditingController _name;
  late final TextEditingController _university;
  late final TextEditingController _course;
  late final TextEditingController _about;
  late final TextEditingController _email;
  late final TextEditingController _telegram;

  @override
  void initState() {
    super.initState();
    // Начальные значения берём из текущего профиля.
    final profile = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: profile.name);
    _university = TextEditingController(text: profile.university);
    _course = TextEditingController(text: profile.course);
    _about = TextEditingController(text: profile.about);
    _email = TextEditingController(text: profile.email);
    _telegram = TextEditingController(text: profile.telegram);
  }

  @override
  void dispose() {
    // Все контроллеры нужно освободить при закрытии экрана.
    _name.dispose();
    _university.dispose();
    _course.dispose();
    _about.dispose();
    _email.dispose();
    _telegram.dispose();
    super.dispose();
  }

  void _save() {
    // validate() запускает все validator: если есть ошибка, не сохраняем.
    if (!_formKey.currentState!.validate()) return;

    context.read<ProfileProvider>().updateInfo(
      name: _name.text.trim(),
      university: _university.text.trim(),
      course: _course.text.trim(),
      about: _about.text.trim(),
      email: _email.text.trim(),
      telegram: _telegram.text.trim(),
    );
    final s = context.read<LanguageProvider>().strings;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.profileSaved)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.editTitle)),
      // Align сверху: форма начинается под заголовком и не прыгает,
      // когда появляется клавиатура.
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    key: const Key('name_field'),
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: s.name),
                    // null означает «ошибок нет», строка — текст ошибки.
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? s.enterName
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('university_field'),
                    controller: _university,
                    decoration: InputDecoration(labelText: s.university),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('course_field'),
                    controller: _course,
                    decoration: InputDecoration(
                      labelText: s.course,
                      hintText: s.courseHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('about_field'),
                    controller: _about,
                    maxLines: 4,
                    decoration: InputDecoration(labelText: s.about),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('email_field'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    // Пустой email допустим, иначе должен быть символ @.
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty || text.contains('@')) return null;
                      return s.wrongEmail;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('telegram_field'),
                    controller: _telegram,
                    decoration: const InputDecoration(labelText: 'Telegram'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('save_profile_button'),
                      onPressed: _save,
                      child: Text(s.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
