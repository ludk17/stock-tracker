import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';

class StocksTrackerApp extends StatelessWidget {
  const StocksTrackerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Stocks Tracker',
    debugShowCheckedModeBanner: false,
    // Dark mode only: no light theme, no toggle.
    theme: buildAppTheme(),
    themeMode: ThemeMode.dark,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const AppShell(),
  );
}
