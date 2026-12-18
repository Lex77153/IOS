import 'package:flutter/foundation.dart';

import '../models/internship.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Internship> _items;

  // Избранное восстанавливается при запуске приложения.
  FavoritesProvider(this._storage) : _items = _storage.loadFavorites();

  List<Internship> get items => List.unmodifiable(_items);

  int get count => _items.length;

  bool isFavorite(int id) => _items.any((e) => e.id == id);

  void toggle(Internship item) {
    // Создаём новый список, а не изменяем старый: так изменение
    // явно является новым состоянием, и виджеты надёжно получают свежие данные.
    if (isFavorite(item.id)) {
      _items = _items.where((e) => e.id != item.id).toList();
    } else {
      _items = [..._items, item];
    }
    _storage.saveFavorites(_items);
    notifyListeners();
  }
}
