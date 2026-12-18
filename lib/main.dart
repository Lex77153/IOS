import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/internship_provider.dart';
import 'providers/language_provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Читаем диск ДО runApp: аккаунт, язык, тема и избранное готовы уже
  // к первому кадру, поэтому нет мигания светлой темы при запуске.
  final storage = await StorageService.create();

  runApp(
    // Общие для всего приложения данные. Тема, избранное и профиль
    // свои у каждого аккаунта — они создаются в app.dart после входа.
    MultiProvider(
      providers: [
        Provider.value(value: storage),
        ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
        // Язык общий для всех аккаунтов и для экрана входа.
        ChangeNotifierProvider(create: (_) => LanguageProvider(storage)),
        // ..load() сразу запускает загрузку списка с сервера.
        ChangeNotifierProvider(
          create: (_) => InternshipProvider(ApiService())..load(),
        ),
      ],
      child: const NewExpApp(),
    ),
  );
}
