import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ios/app.dart';
import 'package:ios/providers/auth_provider.dart';
import 'package:ios/providers/language_provider.dart';
import 'package:ios/providers/internship_provider.dart';
import 'package:ios/providers/profile_provider.dart';
import 'package:ios/providers/theme_provider.dart';
import 'package:ios/screens/home_screen.dart';
import 'package:ios/widgets/internship_card.dart';
import 'package:ios/services/api_service.dart';
import 'package:ios/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> item(
  int id,
  String title,
  String university,
  String format,
  String field,
  num rating,
) {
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

// Название внутри вертикальной карточки списка (в карусели такой же текст).
Finder cardText(String text) =>
    find.descendant(of: find.byType(InternshipCard), matching: find.text(text));

// Вошёл daniel, но профиль у него пустой: так проверяем заполнение с нуля.
const loggedInWithEmptyProfile = <String, Object>{
  'current_user': 'daniel',
  'profile_daniel': '{}',
};

// Приложение собирается так же, как в main.dart.
// По умолчанию экран высокий, чтобы весь список построился без прокрутки.
Future<void> pumpApp(
  WidgetTester tester,
  http.Client client, {
  Size size = const Size(800, 2400),
  Map<String, Object> prefs = loggedInWithEmptyProfile,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(prefs);
  final storage = await StorageService.create();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
        ChangeNotifierProvider(create: (_) => LanguageProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => InternshipProvider(ApiService(client: client))..load(),
        ),
      ],
      child: const NewExpApp(),
    ),
  );
}

// Ввод логина и пароля на экране входа.
Future<void> logIn(WidgetTester tester, String login, String password) async {
  await tester.enterText(find.byKey(const Key('login_field')), login);
  await tester.enterText(find.byKey(const Key('password_field')), password);
  await tester.tap(find.byKey(const Key('login_button')));
  await tester.pumpAndSettle();
}

// Выход через кнопку в шапке профиля.
Future<void> logOut(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('profile_button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('logout_button')));
  await tester.pumpAndSettle();
}

// Вкладка профиля с навыком и экран редактирования: проверяем overflow.
Future<void> visitProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('profile_button')));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);

  await tester.enterText(find.byKey(const Key('skill_field')), 'Dart');
  // «Готово» на клавиатуре добавляет навык (onSubmitted).
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);

  await tester.ensureVisible(find.byKey(const Key('edit_profile_button')));
  await tester.tap(find.byKey(const Key('edit_profile_button')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('save_profile_button')), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Главная'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('сначала загрузка, потом список', (tester) async {
    await pumpApp(tester, okClient());
    expect(find.text('Загружаем стажировки...'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Загружаем стажировки...'), findsNothing);
    expect(cardText('Flutter-разработчик'), findsOneWidget);
    expect(cardText('UX дизайнер'), findsOneWidget);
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
    expect(cardText('Flutter-разработчик'), findsOneWidget);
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
    await tester.tap(cardText('Flutter-разработчик'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('details_favorite_button')));
    await tester.pumpAndSettle();

    // Возвращаемся: значок на панели навигации уже пустой.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets('экран деталей и диалог отклика с профилем', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();
    tester
        .element(find.byType(HomeScreen))
        .read<ProfileProvider>()
        .updateInfo(name: 'Айдар');

    await tester.tap(cardText('UX дизайнер'));
    await tester.pumpAndSettle();
    expect(find.text('Описание стажировки 2'), findsOneWidget);
    expect(find.text('Откликнуться'), findsOneWidget);

    await tester.tap(find.byKey(const Key('apply_button')));
    await tester.pumpAndSettle();
    expect(find.text('Заявка отправлена'), findsOneWidget);
    expect(
      find.text('Айдар, университет КБТУ свяжется с вами.'),
      findsOneWidget,
    );
  });

  testWidgets('отклик без профиля просит заполнить профиль', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(cardText('UX дизайнер'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply_button')));
    await tester.pumpAndSettle();
    expect(find.text('Заполните профиль'), findsOneWidget);
    expect(find.text('Заявка отправлена'), findsNothing);
  });

  testWidgets('профиль: добавление навыка и дубликат', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Ваш профиль'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('skill_field')), 'Flutter');
    await tester.tap(find.byKey(const Key('add_skill_button')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Flutter'), findsOneWidget);

    // Тот же навык в другом регистре не добавляется.
    await tester.enterText(find.byKey(const Key('skill_field')), 'flutter');
    await tester.tap(find.byKey(const Key('add_skill_button')));
    await tester.pumpAndSettle();
    expect(find.text('Такой навык уже есть'), findsOneWidget);
    expect(find.byType(InputChip), findsOneWidget);

    // Удаление навыка крестиком на чипе.
    await tester.tap(
      find.descendant(
        of: find.byType(InputChip),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('редактирование профиля: проверка и сохранение', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit_profile_button')));
    await tester.pumpAndSettle();

    // Пустое имя: показывается ошибка, экран не закрывается.
    await tester.tap(find.byKey(const Key('save_profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя'), findsOneWidget);

    // Email без @ тоже не проходит проверку.
    await tester.enterText(find.byKey(const Key('name_field')), 'Айдар');
    await tester.enterText(find.byKey(const Key('email_field')), 'abc');
    await tester.tap(find.byKey(const Key('save_profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Неверный email'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('email_field')),
      'a@sdu.edu.kz',
    );
    await tester.tap(find.byKey(const Key('save_profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Профиль сохранён'), findsOneWidget);
    expect(find.byKey(const Key('save_profile_button')), findsNothing);
    expect(find.text('Айдар'), findsOneWidget);
    expect(find.text('a@sdu.edu.kz'), findsOneWidget);

    await tester.tap(find.text('Главная'));
    await tester.pumpAndSettle();
    expect(find.text('Привет, Айдар!'), findsOneWidget);
  });

  testWidgets('подходящие по навыкам стажировки появляются в профиле', (
    tester,
  ) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Добавьте навыки, и мы подберём стажировки'),
      findsOneWidget,
    );
    expect(find.byType(InternshipCard), findsNothing);

    // В тестовых данных у всех стажировок есть навык Dart.
    await tester.enterText(find.byKey(const Key('skill_field')), 'dart');
    await tester.tap(find.byKey(const Key('add_skill_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Добавьте навыки, и мы подберём стажировки'),
      findsNothing,
    );
    expect(cardText('Flutter-разработчик'), findsOneWidget);
    expect(cardText('UX дизайнер'), findsOneWidget);
  });

  testWidgets('вкладка избранного: пусто, затем карточка', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('favorites_button')));
    await tester.pumpAndSettle();
    expect(find.text('Пока пусто'), findsOneWidget);

    await tester.tap(find.text('Главная'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    await tester.tap(find.byKey(const Key('favorites_button')));
    await tester.pumpAndSettle();
    expect(find.text('Пока пусто'), findsNothing);
    expect(cardText('Flutter-разработчик'), findsOneWidget);
  });

  testWidgets('вкладка университетов показывает названия', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('universities_button')));
    await tester.pumpAndSettle();
    // Заголовок экрана и подпись кнопки навигации.
    expect(find.text('Университеты'), findsNWidgets(2));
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

    expect(cardText('UX дизайнер'), findsOneWidget);
    expect(cardText('Flutter-разработчик'), findsNothing);
    expect(cardText('Аналитик данных'), findsNothing);
  });

  testWidgets('плитка категории фильтрует список', (tester) async {
    await pumpApp(tester, okClient());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Дизайн'));
    await tester.pumpAndSettle();
    expect(cardText('UX дизайнер'), findsOneWidget);
    expect(cardText('Flutter-разработчик'), findsNothing);

    // Повторное нажатие снимает фильтр.
    await tester.tap(find.text('Дизайн'));
    await tester.pumpAndSettle();
    expect(cardText('Flutter-разработчик'), findsOneWidget);
  });

  testWidgets('маленький экран 320x568 без overflow', (tester) async {
    await pumpApp(tester, okClient(), size: const Size(320, 568));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Остальные вкладки тоже не должны переполняться.
    await tester.tap(find.byKey(const Key('universities_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('favorites_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await visitProfile(tester);

    await tester.ensureVisible(find.text('Flutter-разработчик').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter-разработчик').first);
    await tester.pumpAndSettle();
    expect(find.text('Откликнуться'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('большой экран 1280x800 без overflow', (tester) async {
    await pumpApp(tester, okClient(), size: const Size(1280, 800));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await visitProfile(tester);

    await tester.ensureVisible(find.text('Flutter-разработчик').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter-разработчик').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('без входа — экран входа, неверный пароль — ошибка', (
    tester,
  ) async {
    await pumpApp(tester, okClient(), prefs: {});
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_button')), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await logIn(
      tester,
      'don4ik@narxoz.kz',
      '456',
    ); // пароль от другого аккаунта
    expect(find.text('Неверный логин или пароль'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('вход: свой профиль, иконка и тема у каждого аккаунта', (
    tester,
  ) async {
    await pumpApp(tester, okClient(), prefs: {});
    await tester.pumpAndSettle();

    // Нажатие на демо-аккаунт подставляет логин.
    await tester.tap(find.byKey(const Key('account_daniel')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('password_field')), '123');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.text('Привет, Даниэл!'), findsOneWidget);
    BuildContext home() => tester.element(find.byType(HomeScreen));
    expect(Theme.of(home()).brightness, Brightness.light);

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    // Почта видна в шапке (логин) и в «Контактах».
    expect(find.text('don4ik@narxoz.kz'), findsNWidgets(2));
    expect(find.byIcon(Icons.rocket_launch), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Flutter'), findsOneWidget);

    // Второй аккаунт: тёмная тема, другая иконка и другие навыки.
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    await logIn(tester, 'almassbb@narxoz.kz', '456');
    expect(find.text('Привет, Балтабай!'), findsOneWidget);
    expect(Theme.of(home()).brightness, Brightness.dark);

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('almassbb@narxoz.kz'), findsNWidgets(2));
    expect(find.byIcon(Icons.palette), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Figma'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Flutter'), findsNothing);
  });

  testWidgets('избранное не смешивается между аккаунтами', (tester) async {
    await pumpApp(tester, okClient(), prefs: {});
    await tester.pumpAndSettle();

    await logIn(tester, 'don4ik@narxoz.kz', '123');
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(find.text('1'), findsOneWidget); // значок избранного

    await logOut(tester);
    await logIn(tester, 'almassbb@narxoz.kz', '456');
    expect(find.text('1'), findsNothing); // у второго аккаунта пусто

    await logOut(tester);
    await logIn(tester, 'don4ik@narxoz.kz', '123');
    expect(find.text('1'), findsOneWidget); // избранное daniel на месте
  });

  testWidgets('экран входа без overflow на маленьком экране', (tester) async {
    await pumpApp(tester, okClient(), size: const Size(320, 568), prefs: {});
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('смена языка в профиле переводит интерфейс и сохраняется', (
    tester,
  ) async {
    await pumpApp(tester, okClient(), size: const Size(400, 900));
    await tester.pumpAndSettle();
    expect(find.text('Главная'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('lang_kk')));
    await tester.tap(find.byKey(const Key('lang_kk')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Нижнее меню уже на казахском.
    expect(find.text('Басты'), findsOneWidget);
    expect(find.text('Главная'), findsNothing);

    await tester.tap(find.byKey(const Key('lang_en')));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Выбор записан на диск.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'en');
  });

  testWidgets('язык можно сменить на экране входа', (tester) async {
    await pumpApp(tester, okClient(), size: const Size(320, 568), prefs: {});
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lang_en')));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Demo accounts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
