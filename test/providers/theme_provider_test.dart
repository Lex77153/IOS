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
    final first = ThemeProvider(await StorageService.create());
    expect(first.isDark, false);
    expect(first.themeMode, ThemeMode.light);

    first.toggleTheme();
    expect(first.isDark, true);

    final second = ThemeProvider(await StorageService.create());
    expect(second.isDark, true);
    expect(second.themeMode, ThemeMode.dark);
  });
}
