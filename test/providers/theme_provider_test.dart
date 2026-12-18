import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ios/providers/theme_provider.dart';
import 'package:ios/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('тема сохраняется и восстанавливается', () async {
    final first = ThemeProvider(await StorageService.create(), 'daniel');
    expect(first.isDark, false);
    expect(first.themeMode, ThemeMode.light);

    first.toggleTheme();
    expect(first.isDark, true);

    final second = ThemeProvider(await StorageService.create(), 'daniel');
    expect(second.isDark, true);
    expect(second.themeMode, ThemeMode.dark);
  });

  test('у каждого аккаунта своя тема', () async {
    final storage = await StorageService.create();
    ThemeProvider(storage, 'daniel').toggleTheme(); // daniel включил тёмную

    // Тема другого аккаунта не изменилась.
    expect(ThemeProvider(storage, 'almazbek').isDark, false);
    // Пока тему не меняли, берётся тема аккаунта по умолчанию.
    expect(ThemeProvider(storage, 'almazbek', defaultDark: true).isDark, true);
  });
}
