

import 'package:account_book/routes/routes.dart';
import 'package:account_book/routes/routes_name.dart';
import 'package:account_book/theme/theme_constants.dart';
import 'package:account_book/l10n/app_localizations.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/l10n.dart';

Future  main() async{

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
      // ChangeNotifierProvider<ThemeModel>(
      //   create: ,
      //     builder: (BuildContext context) => ThemeModel(),
      //     child: MyApp()));

  const MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
  static _MyAppState? of(BuildContext context) => context.findAncestorStateOfType<_MyAppState>();

}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void changeTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // theme: Provider.of<ThemeModel>(context).currentTheme,
      supportedLocales: L10n.all,
      // locale: const Locale("ja"),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      title: 'Account Book',
      theme: MyThemes.lightTheme,
      darkTheme: MyThemes.darkTheme,
      themeMode: _themeMode,
      initialRoute: RoutesName.beacon,
      onGenerateRoute: Routes.generateRoute,
    );
  }
}