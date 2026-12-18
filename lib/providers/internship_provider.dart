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
  String? errorMessage;
  String _query = '';
  String? _format; // null означает "все форматы"
  Timer? _debounce;

  InternshipProvider(this._api);

  String get query => _query;

  String? get selectedFormat => _format;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      _all = await _api.fetchInternships();
      status = LoadStatus.success;
    } on ApiException catch (e) {
      status = LoadStatus.error;
      errorMessage = e.message;
    } finally {
      notifyListeners();
    }
  }

  // Список после применения поиска и фильтра по формату.
  List<Internship> get visibleInternships {
    final q = _query.toLowerCase();
    return _all.where((item) {
      final matchesFormat = _format == null || item.format == _format;
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.company.toLowerCase().contains(q) ||
          item.university.toLowerCase().contains(q) ||
          item.city.toLowerCase().contains(q) ||
          item.field.toLowerCase().contains(q);
      return matchesFormat && matchesQuery;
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
