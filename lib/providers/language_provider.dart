import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/storage_service.dart';

// Язык интерфейса: русский, казахский или английский.
class LanguageProvider extends ChangeNotifier {
  final StorageService _storage;
  AppLanguage _language;

  // Язык читаем с диска при создании (до runApp), по умолчанию — русский.
  LanguageProvider(this._storage)
    : _language = AppLanguage.fromCode(_storage.loadLanguage());

  AppLanguage get language => _language;

  // Locale для MaterialApp: системные подписи Flutter тоже переводятся.
  Locale get locale => Locale(_language.code);

  // Все тексты интерфейса на текущем языке.
  AppStrings get strings => AppStrings(_language);

  void setLanguage(AppLanguage language) {
    if (language == _language) return;
    _language = language;
    _storage.saveLanguage(language.code);
    notifyListeners();
  }
}
