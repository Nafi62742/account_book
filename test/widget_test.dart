import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/main.dart';

void main() {
  testWidgets('VaultQuest boots locally without external APIs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalDatabase.instance.init();

    await tester.pumpWidget(const MyApp());
    expect(find.text('VaultQuest'), findsOneWidget);

    // Advance past the 3-second splash timer so no pending timers remain.
    await tester.pump(const Duration(seconds: 4));
  });
}
