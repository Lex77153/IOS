import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/student_profile.dart';
import '../theme/app_theme.dart';

// Проверка логина и пароля.
// Демо-версия: аккаунты записаны прямо в коде. В настоящем приложении
// логин и пароль проверял бы сервер, а пароль не хранился бы в открытом виде.
class AuthService {
  static const List<Account> accounts = [
    Account(
      id: 'daniel',
      password: '123',
      name: 'Даниэл Мейрам',
      icon: Icons.rocket_launch,
      color: AppColors.red,
      darkTheme: false,
      profile: StudentProfile(
        name: 'Даниэл Мейрам',
        university: 'Университет Нархоз',
        course: '3 курс',
        about: 'Изучаю мобильную разработку на Flutter и ищу первую '
            'стажировку в IT.',
        email: 'daniel@example.com',
        skills: ['Flutter', 'Dart', 'Git'],
      ),
    ),
    Account(
      id: 'almazbek',
      password: '456',
      name: 'Балтабай Алмазбек',
      icon: Icons.palette,
      color: Color(0xFF2F5BEA),
      darkTheme: true,
      profile: StudentProfile(
        name: 'Балтабай Алмазбек',
        university: 'КБТУ',
        course: '2 курс',
        about: 'Интересуюсь дизайном интерфейсов и анализом данных.',
        email: 'almazbek@example.com',
        skills: ['Figma', 'SQL', 'Python'],
      ),
    ),
  ];

  // Возвращает аккаунт, если логин и пароль верны, иначе null.
  // Логин не зависит от регистра и пробелов по краям: " Daniel " = "daniel".
  static Account? signIn(String login, String password) {
    final id = login.trim().toLowerCase();
    for (final account in accounts) {
      if (account.id == id && account.password == password) return account;
    }
    return null;
  }

  // Аккаунт по логину: нужен, чтобы восстановить вход после перезапуска.
  static Account? findById(String? id) {
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }
}
