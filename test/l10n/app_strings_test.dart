import 'package:flutter_test/flutter_test.dart';
import 'package:ios/l10n/app_strings.dart';
import 'package:ios/services/api_service.dart';

void main() {
  test('одна строка на трёх языках', () {
    expect(const AppStrings(AppLanguage.ru).apply, 'Откликнуться');
    expect(const AppStrings(AppLanguage.kk).apply, 'Өтінім беру');
    expect(const AppStrings(AppLanguage.en).apply, 'Apply');
  });

  test('формат стажировки переводится, неизвестный остаётся как есть', () {
    const en = AppStrings(AppLanguage.en);
    expect(en.format('online'), 'Online');
    expect(en.format('hybrid'), 'Hybrid');
    expect(en.format('other'), 'other');
    expect(const AppStrings(AppLanguage.ru).format('offline'), 'Офлайн');
  });

  test('ошибка сети на выбранном языке', () {
    expect(
      const AppStrings(AppLanguage.ru).apiError(ApiError.noInternet, null),
      'Нет подключения к интернету',
    );
    expect(
      const AppStrings(AppLanguage.en).apiError(ApiError.server, 500),
      'Server error: code 500',
    );
  });

  test('неизвестный код языка с диска — русский', () {
    expect(AppLanguage.fromCode('kk'), AppLanguage.kk);
    expect(AppLanguage.fromCode(null), AppLanguage.ru);
    expect(AppLanguage.fromCode('de'), AppLanguage.ru);
  });
}
