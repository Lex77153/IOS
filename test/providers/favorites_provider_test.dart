import 'package:flutter_test/flutter_test.dart';
import 'package:ios/models/internship.dart';
import 'package:ios/providers/favorites_provider.dart';
import 'package:ios/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Internship item = Internship(
  id: 1,
  title: 'Стажёр',
  company: 'Nomad Soft',
  university: 'SDU',
  city: 'Алматы',
  format: 'online',
  field: 'IT',
  description: 'Описание',
  deadline: '2027-02-15',
  durationWeeks: 8,
  spots: 5,
  rating: 4.5,
  skills: ['Dart'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggle добавляет и удаляет, count обновляется', () async {
    final provider = FavoritesProvider(await StorageService.create(), 'daniel');
    expect(provider.count, 0);

    provider.toggle(item);
    expect(provider.isFavorite(1), true);
    expect(provider.count, 1);

    provider.toggle(item);
    expect(provider.isFavorite(1), false);
    expect(provider.count, 0);
  });

  test('избранное восстанавливается после перезапуска', () async {
    final first = FavoritesProvider(await StorageService.create(), 'daniel');
    first.toggle(item);

    // Новый провайдер и новый StorageService имитируют перезапуск приложения.
    final second = FavoritesProvider(await StorageService.create(), 'daniel');
    expect(second.count, 1);
    expect(second.items.first.title, 'Стажёр');
  });

  test('у каждого аккаунта своё избранное', () async {
    final storage = await StorageService.create();
    FavoritesProvider(storage, 'daniel').toggle(item);

    expect(FavoritesProvider(storage, 'daniel').count, 1);
    expect(FavoritesProvider(storage, 'almazbek').count, 0);
  });
}
