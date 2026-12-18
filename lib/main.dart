import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/favorites_provider.dart';
import 'providers/internship_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Читаем диск ДО runApp: тема и избранное готовы уже к первому кадру,
  // поэтому нет мигания светлой темы при запуске.
  final storage = await StorageService.create();

  runApp(
    // Единое хранилище состояния: все экраны берут данные из этих провайдеров.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(create: (_) => ProfileProvider(storage)),
        // ..load() сразу запускает загрузку списка с сервера.
        ChangeNotifierProvider(create: (_) => InternshipProvider(ApiService())..load()),
      ],
      child: const InternHubApp(),
    ),
  );
}
