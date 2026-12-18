# Как устроен New EXP

Шпаргалка к защите: из каких частей состоит приложение, как они связаны и где в коде лежит каждый критерий.

## 1. Дерево проекта

```
lib/
├── main.dart                 # запуск: читаем диск, потом runApp()
├── app.dart                  # экран входа или приложение вошедшего аккаунта
├── theme/app_theme.dart      # цвета, шрифты, стили
├── l10n/app_strings.dart     # тексты на русском, казахском, английском
├── models/                   # ДАННЫЕ: как выглядит объект
│   ├── internship.dart       #   стажировка, fromJson / toJson
│   ├── student_profile.dart  #   профиль студента
│   └── account.dart          #   аккаунт: почта, пароль, иконка, тема
├── services/                 # ВНЕШНИЙ МИР: сеть и диск
│   ├── api_service.dart      #   HTTP GET + понятные ошибки
│   ├── storage_service.dart  #   SharedPreferences (диск)
│   └── auth_service.dart     #   демо-аккаунты, проверка пароля
├── providers/                # СОСТОЯНИЕ: ChangeNotifier
│   ├── auth_provider.dart        # кто вошёл
│   ├── language_provider.dart    # язык интерфейса (общий)
│   ├── internship_provider.dart  # список, загрузка, поиск, фильтры
│   ├── theme_provider.dart       # тема аккаунта
│   ├── favorites_provider.dart   # избранное аккаунта
│   └── profile_provider.dart     # профиль и навыки аккаунта
├── screens/                  # ЭКРАНЫ
│   ├── login_screen.dart     #   вход
│   ├── main_screen.dart      #   нижнее меню, 4 вкладки
│   ├── home_screen.dart      #   категории, карусель, список
│   ├── details_screen.dart   #   стажировка, Hero, «Откликнуться»
│   ├── universities_screen.dart
│   ├── favorites_screen.dart
│   ├── profile_screen.dart
│   └── edit_profile_screen.dart
└── widgets/                  # ДЕТАЛИ ЭКРАНОВ, которые повторяются
    ├── internship_card.dart, featured_card.dart, category_tile.dart
    ├── field_avatar.dart (Hero), field_style.dart, section_header.dart
    ├── loading_view.dart, error_view.dart
    └── language_selector.dart (Рус / Қаз / Eng)
```

Правило одной фразой: **модели** описывают данные, **сервисы** достают и сохраняют их, **провайдеры** хранят состояние и сообщают экранам об изменениях, **экраны** собираются из **виджетов**.

## 2. Слои и кто к кому обращается

```mermaid
flowchart TD
    S["Экраны (screens/)<br/>watch в build, read в нажатиях"]
    S --> AP["AuthProvider<br/>кто вошёл"]
    S --> IP["InternshipProvider<br/>список, поиск, фильтры"]
    S --> UP["ThemeProvider, FavoritesProvider,<br/>ProfileProvider — свои у аккаунта"]
    AP --> AS["AuthService<br/>демо-аккаунты"]
    AP --> ST["StorageService<br/>SharedPreferences"]
    IP --> API["ApiService<br/>HTTP GET"]
    UP --> ST
    API --> GH[("GitHub<br/>api/internships.json")]
    ST --> D[("Диск устройства")]
```

Экран **никогда** не ходит в сеть или на диск сам: он только просит провайдер. Поэтому каждый слой можно проверить отдельно — так и сделаны тесты.

## 3. Что происходит при запуске

```mermaid
flowchart TD
    A["main(): ensureInitialized()"] --> B["StorageService.create()<br/>читаем диск ДО runApp"]
    B --> C["runApp: MultiProvider<br/>AuthProvider + InternshipProvider..load()"]
    C --> D{"Кто-то вошёл?<br/>(ключ current_user)"}
    D -- нет --> E["LoginScreen"]
    E -- "почта + пароль верны" --> F
    D -- да --> F["Провайдеры аккаунта<br/>key = ValueKey(логин)"]
    F --> G["MainScreen: 4 вкладки"]
```

Тема читается с диска **до первого кадра**, поэтому тёмная тема не «мигает» светлой при запуске.

## 4. Загрузка списка: три состояния

```mermaid
flowchart LR
    L["loading<br/>LoadingView"] -->|"код 200, JSON разобран"| OK["success<br/>список карточек"]
    L -->|"нет сети, таймаут,<br/>код не 200, плохой JSON"| ER["error<br/>ErrorView + «Повторить»"]
    ER -->|"нажали «Повторить»"| L
    OK -->|"потянули вниз<br/>(Pull-to-Refresh)"| L
```

`ApiService` превращает любую ошибку в понятный текст (`ApiException`), `InternshipProvider` ставит статус `error`, экран показывает `ErrorView` с кнопкой. Приложение не падает.

## 5. Избранное: как значок обновляется сразу

```mermaid
flowchart LR
    T["Нажали ♡ на карточке<br/>context.read().toggle()"] --> P["FavoritesProvider<br/>новый список + notifyListeners()"]
    P --> SV["StorageService<br/>jsonEncode → диск"]
    P --> W1["Карточка<br/>context.watch → ♥"]
    P --> W2["Нижнее меню<br/>Badge с числом"]
    P --> W3["Вкладка «Избранное»"]
```

`read` — в нажатии (только вызвать действие), `watch` — в `build` (перерисоваться при изменении).

## 6. Аккаунты: почему данные не смешиваются

| Что | Даниэл | Алмазбек |
|---|---|---|
| Вход | `don4ik@narxoz.kz` / `123` | `almassbb@narxoz.kz` / `456` |
| Внутренний ключ (`id`) | `daniel` | `almazbek` |
| Избранное на диске | `favorites_daniel` | `favorites_almazbek` |
| Тема на диске | `dark_mode_daniel` | `dark_mode_almazbek` |
| Профиль на диске | `profile_daniel` | `profile_almazbek` |

В `app.dart` провайдеры аккаунта создаются внутри `MultiProvider` с `key: ValueKey(account.id)`. Вошёл другой аккаунт → ключ другой → Flutter создаёт провайдеры заново, и они читают с диска ключи уже этого аккаунта.

## 7. Где в коде каждый критерий

| Критерий | Где смотреть |
|---|---|
| Папки models / providers / screens / widgets | `lib/` (дерево выше) |
| 3+ экранов через Navigator | `Navigator.push` в [internship_card.dart](../lib/widgets/internship_card.dart), [profile_screen.dart](../lib/screens/profile_screen.dart) |
| Hero-анимация | [field_avatar.dart:22](../lib/widgets/field_avatar.dart) |
| PageView-карусель | [home_screen.dart:204](../lib/screens/home_screen.dart) |
| Pull-to-Refresh | [home_screen.dart:58](../lib/screens/home_screen.dart) |
| Provider (ChangeNotifier) | [main.dart](../lib/main.dart), [app.dart](../lib/app.dart), папка `providers/` |
| Значок избранного в меню | [main_screen.dart:55](../lib/screens/main_screen.dart) (`Badge`) |
| `watch` в build, `read` в нажатии | [internship_card.dart:27](../lib/widgets/internship_card.dart) и обработчик ♡ ниже |
| HTTP-запрос с таймаутом | [api_service.dart:38](../lib/services/api_service.dart) |
| `(json['rating'] as num).toDouble()` | [internship.dart:49](../lib/models/internship.dart) |
| Три состояния | [internship_provider.dart:9](../lib/providers/internship_provider.dart) (`LoadStatus`), [home_screen.dart:255](../lib/screens/home_screen.dart) |
| Тема до `runApp()` | [main.dart:11–16](../lib/main.dart) |
| `jsonEncode` на диск | [storage_service.dart:64](../lib/services/storage_service.dart) |
| Поиск с debounce 400 мс | [internship_provider.dart:68](../lib/providers/internship_provider.dart) |
| Иконка и экран загрузки | `assets/icon/`, настройки в конце `pubspec.yaml` |

## 8. Вопросы, которые могут задать

**Чем `context.watch` отличается от `context.read`?**
`watch` подписывает виджет на изменения: когда провайдер вызовет `notifyListeners()`, виджет перестроится. Поэтому он в `build`. `read` просто берёт провайдер один раз, без подписки — для нажатий, где нужно только вызвать метод.

**Зачем `(json['rating'] as num).toDouble()`?**
В JSON рейтинг может прийти как `5` (int) или `4.5` (double). Прямое `as double` упадёт на целом числе. `num` — общий тип для int и double, а `.toDouble()` всегда даёт double.

**Почему тема не мигает при запуске?**
В `main()` мы ждём `StorageService.create()` до `runApp()`. Провайдер темы читает значение синхронно уже готового хранилища, и первый кадр сразу рисуется в нужной теме.

**Что будет без интернета?**
`ApiService` ловит `SocketException` и выдаёт «Нет подключения к интернету». Провайдер ставит статус `error`, экран показывает кнопку «Повторить». Падения нет.

**Как работает Kill App & Restart?**
Каждое изменение темы, избранного и профиля сразу записывается в SharedPreferences. При следующем запуске провайдеры читают эти значения в конструкторе.

**Почему пароли прямо в коде?**
Это демо-версия. В настоящем приложении логин и пароль проверял бы сервер, а пароль не хранился бы открытым текстом.

**Как работает смена языка?**
`LanguageProvider` хранит выбранный язык и сохраняет его на диск. Все тексты лежат в `l10n/app_strings.dart`, у каждой строки три варианта. Экраны берут тексты через `context.watch<LanguageProvider>().strings`, поэтому после `notifyListeners()` весь интерфейс сразу перерисовывается на новом языке.

**Что такое `IndexedStack` в нижнем меню?**
Он держит все 4 вкладки живыми и показывает одну. Поэтому при переключении не сбрасываются прокрутка и введённый текст.
