import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/internship.dart';
import '../models/student_profile.dart';

// Обёртка над SharedPreferences: хранит тему, избранное и профиль на устройстве.
// У каждого аккаунта свои ключи: "favorites_daniel", "favorites_almazbek",
// поэтому данные разных аккаунтов не смешиваются.
class StorageService {
  static const String currentUserKey = 'current_user';
  static const String darkModeKey = 'dark_mode';
  static const String favoritesKey = 'favorites';
  static const String profileKey = 'profile';
  static const String languageKey = 'language'; // общий для всех аккаунтов

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  // getInstance асинхронный, поэтому создаём сервис через статический метод.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // Ключ конкретного аккаунта: key("favorites", "daniel") -> "favorites_daniel".
  String _key(String name, String userId) => '${name}_$userId';

  // Логин аккаунта, который сейчас вошёл (null — никто не вошёл).
  String? loadCurrentUser() => _prefs.getString(currentUserKey);

  Future<void> saveCurrentUser(String? userId) async {
    if (userId == null) {
      await _prefs.remove(currentUserKey);
    } else {
      await _prefs.setString(currentUserKey, userId);
    }
  }

  // Код языка интерфейса: "ru", "kk" или "en" (null — ещё не выбирали).
  // Язык общий: экран входа тоже должен быть на выбранном языке.
  String? loadLanguage() => _prefs.getString(languageKey);

  Future<void> saveLanguage(String code) async {
    await _prefs.setString(languageKey, code);
  }

  // null — тему ещё не меняли, тогда берётся тема аккаунта по умолчанию.
  bool? loadDarkMode(String userId) =>
      _prefs.getBool(_key(darkModeKey, userId));

  Future<void> saveDarkMode(String userId, bool value) async {
    await _prefs.setBool(_key(darkModeKey, userId), value);
  }

  List<Internship> loadFavorites(String userId) {
    try {
      final text = _prefs.getString(_key(favoritesKey, userId));
      if (text == null) return [];
      final data = jsonDecode(text) as List;
      return data
          .map((item) => Internship.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Если данные повреждены, лучше показать пустое избранное, чем упасть.
      return [];
    }
  }

  Future<void> saveFavorites(String userId, List<Internship> items) async {
    final text = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_key(favoritesKey, userId), text);
  }

  // null — профиль ещё не сохраняли, тогда берётся профиль аккаунта по умолчанию.
  StudentProfile? loadProfile(String userId) {
    try {
      final text = _prefs.getString(_key(profileKey, userId));
      if (text == null) return null;
      return StudentProfile.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      // Повреждённый профиль не должен ронять приложение.
      return null;
    }
  }

  Future<void> saveProfile(String userId, StudentProfile profile) async {
    await _prefs.setString(
      _key(profileKey, userId),
      jsonEncode(profile.toJson()),
    );
  }
}
