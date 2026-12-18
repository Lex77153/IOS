import 'package:flutter/material.dart';

import 'student_profile.dart';

// Аккаунт для входа в приложение.
// У каждого аккаунта своя иконка, цвет, тема и профиль по умолчанию.
class Account {
  final String id; // внутренний ключ для данных на диске: "daniel"
  final String login; // почта для входа: "don4ik@narxoz.kz"
  final String password;
  final String name;
  final IconData icon; // иконка на аватаре
  final Color color; // цвет аватара
  final bool darkTheme; // тема при первом входе
  final StudentProfile profile; // профиль при первом входе

  const Account({
    required this.id,
    required this.login,
    required this.password,
    required this.name,
    required this.icon,
    required this.color,
    required this.darkTheme,
    required this.profile,
  });
}
