import 'package:flutter_test/flutter_test.dart';
import 'package:ios/l10n/app_strings.dart';
import 'package:ios/providers/language_provider.dart';
import 'package:ios/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('по умолчанию русский', () async {
    final provider = LanguageProvider(await StorageService.create());
    expect(provider.language, AppLanguage.ru);
    expect(provider.locale.languageCode, 'ru');
  });

  test('язык сохраняется и восстанавливается после перезапуска', () async {
    final first = LanguageProvider(await StorageService.create());
    var notified = 0;
    first.addListener(() => notified++);

    first.setLanguage(AppLanguage.kk);
    expect(first.language, AppLanguage.kk);
    expect(first.strings.apply, 'Өтінім беру');
    expect(notified, 1);

    final second = LanguageProvider(await StorageService.create());
    expect(second.language, AppLanguage.kk);
  });
}
