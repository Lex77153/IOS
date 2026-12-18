import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ios/app.dart';
import 'package:ios/providers/favorites_provider.dart';
import 'package:ios/providers/internship_provider.dart';
import 'package:ios/providers/theme_provider.dart';
import 'package:ios/screens/home_screen.dart';
import 'package:ios/services/api_service.dart';
import 'package:ios/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> item(int id, String title, String university,
    String format, String field, num rating) {
  return {
    'id': id,
    'title': title,
    'company': 'Компания $id',
    'university': university,
    'city': 'Алматы',
    'format': format,
    'field': field,
    'description': 'Описание стажировки $id',
    'deadline': '2027-02-15',
    'durationWeeks': 8,
    'spots': 5,
    'rating': rating,
    'skills': ['Dart', 'Git'],
  };
}

http.Response okResponse() {
  final body = jsonEncode([
    item(1, 'Flutter-разработчик', 'SDU', 'online', 'IT', 4.5),
    item(2, 'UX дизайнер', 'КБТУ', 'offline', 'Дизайн', 5), // целый рейтинг
    item(3, 'Аналитик данных', 'SDU', 'hybrid', 'Аналитика', 4.2),
  ]);
  return http.Response.bytes(
    utf8.encode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

MockClient okClient() => MockClient((request) async => okResponse());

Future<void> pumpApp(WidgetTester tester, http.Client client) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.create();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(
            create: (_) => InternshipProvider(ApiService(client: client))..load()),
      ],
      child: const InternHubApp(),
    ),
  );
}

void main() {
  testWidgets('сначала загрузка, потом список', (tester) async {
    await pumpApp(tester, okClient());
    expect(find.text('Загружаем стажировки...'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Загружаем стажировки...'), findsNothing);
    expect(find.text('Flutter-разработчик'), findsOneWidget);
    expect(find.text('UX дизайнер'), findsOneWidget);
  });

  testWidgets('ошибка и повтор загрузки', (tester) async {
    var fail = true;
    final client = MockClient((request) async {
      if (fail) return http.Response('error', 500);
      return okResponse();
    });
    await pumpApp(tester, client);
    await tester.pumpAndSettle();

    expect(find.text('Ошибка сервера: код 500'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsOneWidget);

    fail = false;
    await tester.tap(find.byKey(const Key('retry_button')));
    await tester.pumpAndSettle();
    expect(find.text('Flutter-разработчик'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsNothing);
  });

  testWidgets('избранное синхронизируется между экранами', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    // Добавляем в избранное с главного экрана: значок показывает 1.
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // Открываем детали и убираем из избранного там.
    await tester.tap(find.text('Flutter-разработчик'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('details_favorite_button')));
    await tester.pumpAndSettle();

    // Возвращаемся: значок на главном экране уже пустой.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets('экран деталей и диалог отклика', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.text('UX дизайнер'));
    await tester.pumpAndSettle();
    expect(find.text('Описание стажировки 2'), findsOneWidget);
    expect(find.text('Откликнуться'), findsOneWidget);

    // Кнопка может быть ниже видимой области: сначала прокручиваем к ней.
    await tester.ensureVisible(find.byKey(const Key('apply_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply_button')));
    await tester.pumpAndSettle();
    expect(find.text('Заявка отправлена'), findsOneWidget);
    expect(find.text('Университет КБТУ свяжется с вами.'), findsOneWidget);
  });

  testWidgets('экран избранного: пусто, затем карточка', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('favorites_button')));
    await tester.pumpAndSettle();
    expect(find.text('Пока пусто. Нажмите ♡ на стажировке.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    await tester.tap(find.byKey(const Key('favorites_button')));
    await tester.pumpAndSettle();
    expect(find.text('Пока пусто. Нажмите ♡ на стажировке.'), findsNothing);
    expect(find.text('Flutter-разработчик'), findsOneWidget);
  });

  testWidgets('экран университетов показывает названия', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('universities_button')));
    await tester.pumpAndSettle();
    expect(find.text('Университеты-партнёры'), findsOneWidget);
    expect(find.widgetWithText(ExpansionTile, 'SDU'), findsOneWidget);
    expect(find.widgetWithText(ExpansionTile, 'КБТУ'), findsOneWidget);
    expect(find.text('Стажировок: 2'), findsOneWidget);
  });

  testWidgets('кнопка темы переключает тему', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    final theme = tester.element(find.byType(HomeScreen)).read<ThemeProvider>();
    expect(theme.isDark, isFalse);

    await tester.tap(find.byKey(const Key('theme_button')));
    await tester.pumpAndSettle();
    expect(theme.isDark, isTrue);
  });

  testWidgets('поиск оставляет только подходящую карточку', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('search_field')), 'дизайн');
    // Поиск с задержкой (debounce) 400 мс.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('UX дизайнер'), findsOneWidget);
    expect(find.text('Flutter-разработчик'), findsNothing);
    expect(find.text('Аналитик данных'), findsNothing);
  });

  testWidgets('маленький экран 320x568 без overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Flutter-разработчик'));
    await tester.pumpAndSettle();
    expect(find.text('Откликнуться'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('большой экран 1280x800 без overflow', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Flutter-разработчик'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
