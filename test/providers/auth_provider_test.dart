import 'package:flutter_test/flutter_test.dart';
import 'package:ios/providers/auth_provider.dart';
import 'package:ios/services/auth_service.dart';
import 'package:ios/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('signIn проверяет логин и пароль', () {
    expect(
      AuthService.signIn('don4ik@narxoz.kz', '123')?.name,
      'Даниэл Мейрам',
    );
    expect(
      AuthService.signIn('almassbb@narxoz.kz', '456')?.name,
      'Балтабай Алмазбек',
    );
    // Логин без учёта регистра и пробелов по краям.
    expect(AuthService.signIn(' Don4ik@Narxoz.kz ', '123')?.id, 'daniel');
    // Чужой пароль и старый логин без почты не подходят.
    expect(AuthService.signIn('don4ik@narxoz.kz', '456'), isNull);
    expect(AuthService.signIn('daniel', '123'), isNull);
  });

  test('вход, выход и восстановление после перезапуска', () async {
    final auth = AuthProvider(await StorageService.create());
    expect(auth.account, isNull);

    expect(auth.login('don4ik@narxoz.kz', '000'), false);
    expect(auth.account, isNull);

    expect(auth.login('don4ik@narxoz.kz', '123'), true);
    expect(auth.account?.id, 'daniel');
    await Future<void>.delayed(Duration.zero);

    // «Перезапуск»: новый провайдер помнит, кто вошёл.
    final restarted = AuthProvider(await StorageService.create());
    expect(restarted.account?.id, 'daniel');

    restarted.logout();
    expect(restarted.account, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(AuthProvider(await StorageService.create()).account, isNull);
  });
}
