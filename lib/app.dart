import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class InternHubApp extends StatelessWidget {
  const InternHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: при смене темы MaterialApp перестраивается автоматически.
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'InternHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
