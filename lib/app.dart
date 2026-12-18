import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class NewExpApp extends StatelessWidget {
  const NewExpApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: после входа или выхода приложение перестраивается само.
    final account = context.watch<AuthProvider>().account;

    // Никто не вошёл — показываем экран входа.
    if (account == null) {
      return MaterialApp(
        title: 'New EXP',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginScreen(),
      );
    }

    final storage = context.watch<StorageService>();
    // Свои провайдеры для каждого аккаунта. key = логин: когда входит
    // другой аккаунт, провайдеры создаются заново и читают с диска
    // уже его тему, избранное и профиль.
    return MultiProvider(
      key: ValueKey(account.id),
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            storage,
            account.id,
            defaultDark: account.darkTheme,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(storage, account.id),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ProfileProvider(storage, account.id, initial: account.profile),
        ),
      ],
      child: const _AccountApp(),
    );
  }
}

// Приложение вошедшего аккаунта: его тема и главный экран с вкладками.
class _AccountApp extends StatelessWidget {
  const _AccountApp();

  @override
  Widget build(BuildContext context) {
    // watch: при смене темы MaterialApp перестраивается автоматически.
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'New EXP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const MainScreen(),
    );
  }
}
