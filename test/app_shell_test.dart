import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/app/navigation/app_shell.dart';
import 'package:vault_quest/app/routes/routes.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/core/theme/theme_constants.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/features/transactions/widgets/entry_tile.dart';

/// Pumps the app shell. [width] is in logical pixels; [textScale] mimics
/// the phone's font-size setting.
Future<void> pumpShell(
  WidgetTester tester, {
  required bool dark,
  double width = 360,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = Size(width * 3, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: MyThemes.lightTheme,
      darkTheme: MyThemes.darkTheme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      onGenerateRoute: Routes.generateRoute,
      // The phone's font setting, then the app's own adaptive scale.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Builder(builder: (c) => AppTextScale.builder(c, child)),
      ),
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

  // Normal phone in light and dark mode, a small phone with large text, and
  // a tablet.
  const configs = [
    (dark: false, width: 360.0, scale: 1.0),
    (dark: true, width: 360.0, scale: 1.0),
    (dark: false, width: 320.0, scale: 1.3),
    (dark: false, width: 800.0, scale: 1.0), // tablet: text grows
  ];

  for (final c in configs) {
    testWidgets('every screen renders without layout errors '
        '(dark: ${c.dark}, ${c.width.toInt()}dp, text x${c.scale})', (
      tester,
    ) async {
      await pumpShell(tester, dark: c.dark, width: c.width, textScale: c.scale);

      // Log Entry, in each type.
      await tester.tap(find.byTooltip(AppStrings.addEntryTooltip));
      await tester.pumpAndSettle();
      for (final type in [AppStrings.income, AppStrings.vaultSave]) {
        await tester.tap(find.text(type).first);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Edit an entry from Home.
      await tester.tap(find.byType(EntryTile).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.editEntry), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Search.
      await tester.tap(find.byTooltip(AppStrings.searchEntries));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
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
      // Scroll the type tabs out from behind the floating + button first.
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.income).last);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.logEntry), findsNothing);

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

  testWidgets('editing an entry from Home saves the change', (tester) async {
    await pumpShell(tester, dark: false);

    await tester.tap(find.text('Food').first);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.editEntry), findsOneWidget);
    expect(find.text(AppStrings.saveChanges), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '1500');
    await tester.tap(find.text(AppStrings.saveChanges));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.editEntry), findsNothing);
    final food = (await LocalDatabase.instance.getTransactions(
      email: LocalDatabase.defaultDemoEmail,
    )).where((t) => t.memo == 'Lunch & coffee');
    expect(food.single.amount, 1500);
  });
}
