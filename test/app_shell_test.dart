import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/app/navigation/app_shell.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/core/theme/theme_constants.dart';
import 'package:vault_quest/data/local/local_database.dart';

Future<void> pumpShell(WidgetTester tester, {required bool dark}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: MyThemes.lightTheme,
      darkTheme: MyThemes.darkTheme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const Footer(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Loads the real Roboto and Material Icons fonts from the Flutter SDK so
/// text is measured like on a phone. The default test font draws every glyph
/// as a full square and makes most rows look like they overflow.
Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    var any = false;
    for (final f in files) {
      final file = File('$dir/$f');
      if (!file.existsSync()) continue;
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
      any = true;
    }
    if (any) await loader.load();
  }

  await load('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

void main() {
  setUpAll(loadRealFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LocalDatabase.instance.debugReset();
    await LocalDatabase.instance.init();
  });

  for (final dark in [false, true]) {
    testWidgets('every tab renders without layout errors (dark: $dark)', (
      tester,
    ) async {
      await pumpShell(tester, dark: dark);
      expect(find.text(AppStrings.navTrophies), findsOneWidget);

      await tester.tap(find.text(AppStrings.navStats));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.treasuryAnalytics), findsOneWidget);
      expect(find.text(AppStrings.spendingTrend), findsOneWidget);

      // Switch timeframe and breakdown type.
      await tester.tap(find.text(AppStrings.yearly));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.daily));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.income).last);
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.navTrophies));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.trophyRoom), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Monthly Champion'),
        300,
        scrollable: find.byType(Scrollable).last,
      );

      await tester.tap(find.text(AppStrings.navProfile));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.vaultProfile), findsOneWidget);
      expect(find.text(AppStrings.trophyRoom), findsNothing);
    });
  }

  testWidgets('home search button opens search and finds entries', (
    tester,
  ) async {
    await pumpShell(tester, dark: false);
    expect(find.byIcon(Icons.pie_chart_rounded), findsOneWidget); // nav only

    await tester.tap(find.byTooltip(AppStrings.searchEntries));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.searchHint), findsOneWidget);
    expect(find.text(AppStrings.noSearchResults), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noSearchResults), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(AppStrings.searchEntries), findsOneWidget);
  });

  testWidgets('round add button opens the entry screen and closes again', (
    tester,
  ) async {
    await pumpShell(tester, dark: false);

    await tester.tap(find.byTooltip(AppStrings.addEntryTooltip));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logEntry), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logEntry), findsNothing);
    expect(find.byTooltip(AppStrings.addEntryTooltip), findsOneWidget);
  });
}
