// Тексты интерфейса на трёх языках.
// Каждая строка записана сразу в трёх вариантах: _t(русский, казахский, английский).
// Данные стажировок (названия, описания, города) приходят с сервера и не переводятся.

import '../services/api_service.dart';

// Языки приложения: код для Locale и название для переключателя.
enum AppLanguage {
  ru('ru', 'Рус'),
  kk('kk', 'Қаз'),
  en('en', 'Eng');

  final String code;
  final String shortName;

  const AppLanguage(this.code, this.shortName);

  // Язык по коду с диска; неизвестный код — русский.
  static AppLanguage fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return ru;
  }
}

class AppStrings {
  final AppLanguage language;

  const AppStrings(this.language);

  // Выбирает вариант строки для текущего языка.
  String _t(String ru, String kk, String en) {
    switch (language) {
      case AppLanguage.ru:
        return ru;
      case AppLanguage.kk:
        return kk;
      case AppLanguage.en:
        return en;
    }
  }

  // Вход
  String get appTagline => _t(
    'Бесплатные стажировки для студентов',
    'Студенттерге арналған тегін тағылымдамалар',
    'Free internships for students',
  );
  String get loginTitle => _t('Вход', 'Кіру', 'Sign in');
  String get email => _t('Почта', 'Пошта', 'Email');
  String get password => _t('Пароль', 'Құпиясөз', 'Password');
  String get showPassword =>
      _t('Показать пароль', 'Құпиясөзді көрсету', 'Show password');
  String get hidePassword =>
      _t('Скрыть пароль', 'Құпиясөзді жасыру', 'Hide password');
  String get signIn => _t('Войти', 'Кіру', 'Sign in');
  String get demoAccounts =>
      _t('Демо-аккаунты', 'Демо-аккаунттар', 'Demo accounts');
  String get wrongLogin => _t(
    'Неверный логин или пароль',
    'Пошта немесе құпиясөз қате',
    'Wrong email or password',
  );

  // Нижнее меню
  String get tabHome => _t('Главная', 'Басты', 'Home');
  String get tabUniversities => _t('Университеты', 'ЖОО', 'Universities');
  String get tabFavorites => _t('Избранное', 'Таңдаулы', 'Saved');
  String get tabProfile => _t('Профиль', 'Профиль', 'Profile');

  // Главная
  String hello(String name) =>
      _t('Привет, $name!', 'Сәлем, $name!', 'Hi, $name!');
  String get helloStudent =>
      _t('Привет, студент!', 'Сәлем, студент!', 'Hi, student!');
  String get homeTitle => _t(
    'Найди стажировку мечты',
    'Арман тағылымдамаңды тап',
    'Find your dream internship',
  );
  String get searchHint => _t(
    'Профессия, компания, город',
    'Мамандық, компания, қала',
    'Job, company, city',
  );
  String get changeTheme =>
      _t('Сменить тему', 'Теманы ауыстыру', 'Change theme');
  String get categories => _t('Категории', 'Санаттар', 'Categories');
  String get popular => _t('Популярные', 'Танымал', 'Popular');
  String get allFormats => _t('Все', 'Барлығы', 'All');
  String get allInternships =>
      _t('Все стажировки', 'Барлық тағылымдамалар', 'All internships');
  String get nothingFound =>
      _t('Ничего не найдено', 'Ештеңе табылмады', 'Nothing found');

  // Формат стажировки: значение из JSON -> подпись.
  String format(String value) {
    switch (value) {
      case 'online':
        return _t('Онлайн', 'Онлайн', 'Online');
      case 'offline':
        return _t('Офлайн', 'Офлайн', 'On-site');
      case 'hybrid':
        return _t('Гибрид', 'Гибрид', 'Hybrid');
      default:
        return value;
    }
  }

  // Сфера стажировки: значение из JSON -> подпись.
  String field(String value) {
    switch (value) {
      case 'Дизайн':
        return _t('Дизайн', 'Дизайн', 'Design');
      case 'Маркетинг':
        return _t('Маркетинг', 'Маркетинг', 'Marketing');
      case 'Финансы':
        return _t('Финансы', 'Қаржы', 'Finance');
      case 'Аналитика':
        return _t('Аналитика', 'Аналитика', 'Analytics');
      default:
        return value; // IT и неизвестные сферы — как есть
    }
  }

  // Карточка и экран стажировки
  String weeks(int count) => _t('$count нед.', '$count апта', '$count wk');
  String get free => _t('Бесплатно', 'Тегін', 'Free');
  String get freeInternship =>
      _t('Бесплатная стажировка', 'Тегін тағылымдама', 'Free internship');
  String get addToFavorites => _t('В избранное', 'Таңдаулыға қосу', 'Save');
  String get formatLabel => _t('Формат', 'Формат', 'Format');
  String get city => _t('Город', 'Қала', 'City');
  String get duration => _t('Длительность', 'Ұзақтығы', 'Duration');
  String get spots => _t('Мест', 'Орын', 'Spots');
  String get skills => _t('Навыки', 'Дағдылар', 'Skills');
  String get description => _t('Описание', 'Сипаттама', 'Description');
  String deadline(String date) =>
      _t('Дедлайн: $date', 'Соңғы мерзім: $date', 'Deadline: $date');
  String get apply => _t('Откликнуться', 'Өтінім беру', 'Apply');
  String get fillProfileTitle =>
      _t('Заполните профиль', 'Профильді толтырыңыз', 'Complete your profile');
  String get fillProfileText => _t(
    'Чтобы откликнуться, добавьте имя во вкладке «Профиль».',
    'Өтінім беру үшін «Профиль» бөлімінде атыңызды қосыңыз.',
    'To apply, add your name in the Profile tab.',
  );
  String get applicationSent =>
      _t('Заявка отправлена', 'Өтінім жіберілді', 'Application sent');
  String applicationText(String name, String university) => _t(
    '$name, университет $university свяжется с вами.',
    '$name, $university сізбен хабарласады.',
    '$name, $university will contact you.',
  );

  // Университеты
  String get universitiesTitle =>
      _t('Университеты', 'Университеттер', 'Universities');
  String internshipsCount(int count) =>
      _t('Стажировок: $count', 'Тағылымдамалар: $count', 'Internships: $count');

  // Избранное
  String get favoritesTitle => _t('Избранное', 'Таңдаулы', 'Saved');
  String get emptyTitle => _t('Пока пусто', 'Әзірге бос', 'Nothing saved yet');
  String get emptyText => _t(
    'Нажмите ♡ на стажировке, чтобы сохранить её',
    'Сақтау үшін тағылымдамадағы ♡ белгісін басыңыз',
    'Tap ♡ on an internship to save it',
  );

  // Профиль
  String get yourProfile =>
      _t('Ваш профиль', 'Сіздің профиліңіз', 'Your profile');
  String get logout => _t('Выйти из аккаунта', 'Аккаунттан шығу', 'Log out');
  String get editProfile =>
      _t('Редактировать профиль', 'Профильді өңдеу', 'Edit profile');
  String get about => _t('О себе', 'Өзім туралы', 'About me');
  String get tellAbout => _t(
    'Расскажите о себе',
    'Өзіңіз туралы жазыңыз',
    'Tell us about yourself',
  );
  String get newSkillHint => _t(
    'Новый навык, например Flutter',
    'Жаңа дағды, мысалы Flutter',
    'New skill, for example Flutter',
  );
  String get addSkill => _t('Добавить навык', 'Дағды қосу', 'Add skill');
  String get skillExists => _t(
    'Такой навык уже есть',
    'Бұл дағды бар',
    'You already have this skill',
  );
  String get contacts => _t('Контакты', 'Байланыс', 'Contacts');
  String get addContacts => _t(
    'Добавьте email или Telegram',
    'Email немесе Telegram қосыңыз',
    'Add email or Telegram',
  );
  String get matching =>
      _t('Подходят по навыкам', 'Дағдыларға сай', 'Matching your skills');
  String get addSkillsHint => _t(
    'Добавьте навыки, и мы подберём стажировки',
    'Дағдыларыңызды қосыңыз, біз тағылымдама іріктейміз',
    'Add skills and we will match internships',
  );
  String get languageTitle => _t('Язык', 'Тіл', 'Language');

  // Редактирование профиля
  String get editTitle => _t('Редактирование', 'Өңдеу', 'Edit profile');
  String get name => _t('Имя', 'Аты-жөні', 'Name');
  String get enterName =>
      _t('Введите имя', 'Атыңызды енгізіңіз', 'Enter your name');
  String get university => _t('Университет', 'Университет', 'University');
  String get course => _t('Курс', 'Курс', 'Year');
  String get courseHint => _t('3 курс', '3 курс', '3rd year');
  String get wrongEmail => _t('Неверный email', 'Email қате', 'Invalid email');
  String get save => _t('Сохранить', 'Сақтау', 'Save');
  String get profileSaved =>
      _t('Профиль сохранён', 'Профиль сақталды', 'Profile saved');

  // Загрузка и ошибки
  String get loading => _t(
    'Загружаем стажировки...',
    'Тағылымдамалар жүктелуде...',
    'Loading internships...',
  );
  String get retry => _t('Повторить', 'Қайталау', 'Try again');

  // Текст ошибки сети на выбранном языке.
  String apiError(ApiError? error, int? statusCode) {
    switch (error) {
      case ApiError.noInternet:
        return _t(
          'Нет подключения к интернету',
          'Интернетке қосылу жоқ',
          'No internet connection',
        );
      case ApiError.timeout:
        return _t(
          'Сервер не отвечает, попробуйте позже',
          'Сервер жауап бермейді, кейінірек көріңіз',
          'The server isn\'t responding. Try again later.',
        );
      case ApiError.badData:
        return _t(
          'Неверный формат данных',
          'Деректер пішімі қате',
          'Invalid data format',
        );
      case ApiError.server:
        return _t(
          'Ошибка сервера: код $statusCode',
          'Сервер қатесі: код $statusCode',
          'Server error: code $statusCode',
        );
      case null:
        return _t('Ошибка', 'Қате', 'Error');
    }
  }
}
