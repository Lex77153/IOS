# New EXP

<p align="center"><img src="assets/icon/app_icon.png" width="160" alt="Логотип New EXP"></p>

Мобильное приложение на Flutter для студентов: поиск **бесплатных стажировок**, которые проводятся вместе с университетами-партнёрами. Помогает набраться опыта для будущей карьеры.

## Скриншоты

| Главный экран | Тёмная тема | Стажировка |
|---|---|---|
| ![Главный экран](docs/screenshots/home_light.png) | ![Тёмная тема](docs/screenshots/home_dark.png) | ![Стажировка](docs/screenshots/details.png) |

| Профиль | Редактирование профиля | Университеты-партнёры |
|---|---|---|
| ![Профиль](docs/screenshots/profile.png) | ![Редактирование](docs/screenshots/edit_profile.png) | ![Университеты](docs/screenshots/universities.png) |

| Избранное | Нет интернета |
|---|---|
| ![Избранное](docs/screenshots/favorites.png) | ![Ошибка](docs/screenshots/error.png) |

## Дизайн

Цвета университета Нархоз: красный `#D6001C`, белый и светло-серый фон `#F2F2F5`. Красная градиентная шапка с закруглёнными углами, белые карточки с мягкой тенью, плитки категорий, карусель популярных стажировок и нижнее меню. Заголовки набраны шрифтом **Unbounded**, основной текст — **Manrope** (файлы лежат в `assets/fonts`). Все цвета и стили собраны в одном файле `lib/theme/app_theme.dart`.

**Логотип и иконка.** Логотип New EXP я нарисовал сам в фоторедакторе. Из него собраны иконка приложения (пакет `flutter_launcher_icons`) и экран загрузки при запуске — красный фон с логотипом (пакет `flutter_native_splash`). Исходные картинки лежат в `assets/icon`.

## Возможности

- Список стажировок загружается с сервера по REST API (HTTP GET, JSON).
- Три состояния экрана: **загрузка → список → ошибка с кнопкой «Повторить»**.
- Pull-to-Refresh: потяните список вниз, чтобы обновить данные.
- Поиск по названию, компании, университету, городу и сфере (с задержкой 400 мс — debounce).
- Фильтр по формату (онлайн, офлайн, гибрид) и по категории (IT, Дизайн, Маркетинг...).
- Карусель «Популярные» (PageView) с лучшими стажировками по рейтингу.
- Нижнее меню: Главная, Университеты, Избранное (со значком количества), Профиль.
- Профиль студента: имя, университет, курс, о себе, контакты и навыки (добавление и удаление), форма редактирования с проверкой полей. По навыкам подбираются подходящие стажировки, а отклик возможен только после заполнения имени.
- Экран стажировки с Hero-анимацией иконки и кнопкой «Откликнуться».
- Избранное: значок с количеством в нижнем меню обновляется сразу.
- Университеты-партнёры и их стажировки.
- Светлая и тёмная тема.
- Тема, избранное и профиль сохраняются на устройстве и восстанавливаются после перезапуска.

## Структура проекта

```
lib/
├── main.dart              # точка входа: загрузка данных с диска до runApp()
├── app.dart               # MaterialApp
├── theme/
│   └── app_theme.dart     # цвета и стили (красный и белый)
├── models/
│   ├── internship.dart       # модель стажировки, fromJson / toJson
│   └── student_profile.dart  # профиль студента, fromJson / toJson
├── services/
│   ├── api_service.dart     # HTTP-запрос и обработка ошибок
│   └── storage_service.dart # SharedPreferences: тема, избранное, профиль
├── providers/
│   ├── internship_provider.dart # список, статус загрузки, поиск, фильтр
│   ├── favorites_provider.dart  # избранное
│   ├── profile_provider.dart    # профиль и навыки
│   └── theme_provider.dart      # тема
├── screens/
│   ├── main_screen.dart        # нижнее меню и вкладки
│   ├── home_screen.dart        # категории, карусель, список
│   ├── details_screen.dart
│   ├── favorites_screen.dart
│   ├── profile_screen.dart     # вкладка «Профиль»
│   ├── edit_profile_screen.dart # форма редактирования
│   └── universities_screen.dart
└── widgets/
    ├── internship_card.dart    # карточка стажировки
    ├── featured_card.dart      # карточка карусели
    ├── category_tile.dart      # плитка категории
    ├── section_header.dart
    ├── field_avatar.dart       # иконка сферы (Hero)
    ├── field_style.dart        # иконка сферы и общий красный градиент
    ├── loading_view.dart
    └── error_view.dart
assets/
├── icon/                  # логотип: иконка приложения и экран загрузки
└── fonts/                 # шрифты Unbounded и Manrope (лицензия OFL)
api/
└── internships.json       # данные, которые отдаёт REST API
test/                      # unit- и widget-тесты
```

## Архитектура

- **Состояние:** Provider (`ChangeNotifier`). Все экраны берут данные из четырёх провайдеров, созданных в `main.dart` через `MultiProvider`.
- **`context.watch`** — в методе `build`, чтобы виджет перестраивался при изменениях.
- **`context.read`** — в обработчиках нажатий, где нужно только вызвать действие.
- **Сеть:** `ApiService` делает GET-запрос к `api/internships.json` на GitHub и превращает ошибки (`SocketException`, `TimeoutException`, неверный JSON, код ответа не 200) в понятные сообщения.
- **Хранение:** `StorageService` сохраняет тему (`bool`), избранное и профиль (`jsonEncode`) в SharedPreferences.

## Зависимости

| Пакет | Для чего |
|---|---|
| [provider](https://pub.dev/packages/provider) | глобальное состояние |
| [http](https://pub.dev/packages/http) | запросы к REST API |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | сохранение темы и избранного на диск |
| flutter_test, flutter_lints | тесты и проверка стиля кода |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) | иконка приложения для Android и iOS |
| [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) | экран загрузки с логотипом |
| Unbounded, Manrope (в `assets/fonts`) | шрифты заголовков и основного текста, лицензия SIL OFL |

## Запуск

```bash
flutter pub get
flutter run
```

Источник данных можно заменить при запуске:

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:8080/internships.json
```

## Тесты

```bash
flutter analyze
flutter test
```

Тесты проверяют разбор JSON, обработку ошибок сети, профиль и навыки, сохранение избранного, темы и профиля после «перезапуска», три состояния экрана, кнопку «Повторить», синхронизацию значка избранного, навигацию и отсутствие overflow на маленьком (320×568) и большом (1280×800) экранах.
