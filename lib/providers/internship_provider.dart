import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/internship.dart';
import '../services/api_service.dart';

// Три состояния экрана списка: загрузка, успех, ошибка.
enum LoadStatus { loading, success, error }

class InternshipProvider extends ChangeNotifier {
  final ApiService _api;

  LoadStatus status = LoadStatus.loading;
  List<Internship> _all = [];
  ApiException? error; // последняя ошибка загрузки (тип и код)
  String _query = '';
  String? _format; // null означает "все форматы"
  String? _field; // null означает "все направления"
  Timer? _debounce;

  InternshipProvider(this._api);

  String get query => _query;

  String? get selectedFormat => _format;

  String? get selectedField => _field;

  // Все загруженные стажировки (без фильтров) - нужны для подбора по навыкам.
  List<Internship> get allInternships => List.unmodifiable(_all);

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();

    try {
      _all = await _api.fetchInternships();
      status = LoadStatus.success;
    } on ApiException catch (e) {
      status = LoadStatus.error;
      error = e;
    } finally {
      notifyListeners();
    }
  }

  // Список после применения поиска и фильтра по формату.
  List<Internship> get visibleInternships {
    final q = _query.toLowerCase();
    return _all.where((item) {
      final matchesFormat = _format == null || item.format == _format;
      final matchesField = _field == null || item.field == _field;
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.company.toLowerCase().contains(q) ||
          item.university.toLowerCase().contains(q) ||
          item.city.toLowerCase().contains(q) ||
          item.field.toLowerCase().contains(q);
      return matchesFormat && matchesField && matchesQuery;
    }).toList();
  }

  void setQuery(String text) {
    // Не фильтруем на каждое нажатие клавиши: ждём 400 мс после последнего символа.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = text.trim();
      notifyListeners();
    });
  }

  void setFormat(String? format) {
    _format = format;
    notifyListeners();
  }

  // Повторное нажатие на то же направление снимает фильтр.
  void setField(String? field) {
    _field = (field == _field) ? null : field;
    notifyListeners();
  }

  // Топ-5 стажировок по рейтингу для карусели.
  List<Internship> get featured {
    // Копируем список, чтобы sort не изменил исходный _all.
    final sorted = [..._all]..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(5).toList();
  }

  // Уникальные направления по алфавиту (для плиток категорий).
  List<String> get fields {
    final names = _all.map((e) => e.field).toSet().toList();
    names.sort();
    return names;
  }

  // Уникальные университеты-партнёры по алфавиту.
  List<String> get universities {
    final names = _all.map((e) => e.university).toSet().toList();
    names.sort();
    return names;
  }

  // Все стажировки университета (без учёта поиска на главном экране).
  List<Internship> internshipsForUniversity(String name) {
    return _all.where((e) => e.university == name).toList();
  }

  int countForUniversity(String name) {
    return internshipsForUniversity(name).length;
  }

  @override
  void dispose() {
    // Таймер нужно отменить, иначе он сработает после закрытия провайдера.
    _debounce?.cancel();
    super.dispose();
  }
}
