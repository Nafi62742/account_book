import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vault_quest/core/theme/app_text_scale.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/sync/sheet_sync_service.dart';
import 'package:vault_quest/l10n/app_localizations.dart';
import 'package:vault_quest/app/routes/routes.dart';
import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/core/theme/theme_constants.dart';

import 'package:vault_quest/l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.init();

  // Optional Google Sheet sync: does nothing unless the player linked a sheet.
  SheetSyncService.instance.attach();
  unawaited(SheetSyncService.instance.syncNow());

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  /// Switches the app's theme mode from anywhere below [MyApp].
  static void setThemeMode(BuildContext context, ThemeMode themeMode) =>
      context.findAncestorStateOfType<_MyAppState>()?.changeTheme(themeMode);
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pick up edits made in the sheet while the app was in the background.
    if (state == AppLifecycleState.resumed) {
      SheetSyncService.instance.scheduleSync();
    }
  }

  ThemeMode _themeMode = LocalDatabase.instance.isDarkMode
      ? ThemeMode.dark
      : ThemeMode.light;

  void changeTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      supportedLocales: L10n.all,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      title: 'VaultQuest',
      theme: MyThemes.lightTheme,
      darkTheme: MyThemes.darkTheme,
      themeMode: _themeMode,
      initialRoute: RoutesName.splash,
      onGenerateRoute: Routes.generateRoute,
      // Text size adapts to the screen (and the phone's font setting).
      builder: AppTextScale.builder,
    );
  }
}
