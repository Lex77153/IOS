import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/internship.dart';

// Обёртка над SharedPreferences: хранит тему и избранное на устройстве.
class StorageService {
  static const String darkModeKey = 'dark_mode';
  static const String favoritesKey = 'favorites';

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  // getInstance асинхронный, поэтому создаём сервис через статический метод.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool value) async {
    await _prefs.setBool(darkModeKey, value);
  }

  List<Internship> loadFavorites() {
    try {
      final text = _prefs.getString(favoritesKey);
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

  Future<void> saveFavorites(List<Internship> items) async {
    final text = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(favoritesKey, text);
  }
}
