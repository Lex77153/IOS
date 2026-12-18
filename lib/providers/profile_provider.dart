import 'package:flutter/foundation.dart';

import '../models/internship.dart';
import '../models/student_profile.dart';
import '../services/storage_service.dart';

// Профиль студента: данные читаем с диска при создании и сохраняем при каждом изменении.
class ProfileProvider extends ChangeNotifier {
  final StorageService _storage;
  final String _userId; // логин аккаунта: у каждого свой профиль
  StudentProfile _profile;

  // Профиль с диска; если его ещё не сохраняли — профиль аккаунта по умолчанию.
  ProfileProvider(
    this._storage,
    this._userId, {
    StudentProfile initial = const StudentProfile.empty(),
  }) : _profile = _storage.loadProfile(_userId) ?? initial;

  StudentProfile get profile => _profile;

  // Обновляем текстовые поля; незаданные остаются прежними.
  void updateInfo({
    String? name,
    String? university,
    String? course,
    String? about,
    String? email,
    String? telegram,
  }) {
    _profile = _profile.copyWith(
      name: name,
      university: university,
      course: course,
      about: about,
      email: email,
      telegram: telegram,
    );
    _saveAndNotify();
  }

  // Возвращает false, если навык пустой или уже есть (без учёта регистра).
  bool addSkill(String skill) {
    final s = skill.trim();
    if (s.isEmpty) return false;
    final exists = _profile.skills.any((e) => e.toLowerCase() == s.toLowerCase());
    if (exists) return false;
    // Новый список, а не add: так состояние меняется предсказуемо.
    _profile = _profile.copyWith(skills: [..._profile.skills, s]);
    _saveAndNotify();
    return true;
  }

  void removeSkill(String skill) {
    _profile = _profile.copyWith(
      skills: _profile.skills.where((e) => e != skill).toList(),
    );
    _saveAndNotify();
  }

  // Стажировки, в которых есть хотя бы один навык из профиля.
  List<Internship> matchingInternships(List<Internship> all) {
    final mine = _profile.skills.map((e) => e.toLowerCase()).toSet();
    return all
        .where((item) => item.skills.any((s) => mine.contains(s.toLowerCase())))
        .toList();
  }

  void _saveAndNotify() {
    _storage.saveProfile(_userId, _profile);
    notifyListeners();
  }
}
