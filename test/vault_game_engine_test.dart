import 'package:flutter_test/flutter_test.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';

void main() {
  group('VaultGameEngine', () {
    test('awards more daily points when the user saves more money', () {
      final date = DateTime(2026, 12, 10);
      final lowSave = VaultGameEngine.evaluateDay(
        date: date,
        dailyBudget: 3000,
        dayItems: [
          Accounts(datatype: 1, amount: 2500, date: '2026-12-10'),
        ],
      );
      final highSave = VaultGameEngine.evaluateDay(
        date: date,
        dailyBudget: 3000,
        dayItems: [
          Accounts(datatype: 1, amount: 500, date: '2026-12-10'),
          Accounts(datatype: 2, amount: 1000, date: '2026-12-10'),
        ],
      );

      expect(highSave.totalSaved, greaterThan(lowSave.totalSaved));
      expect(highSave.totalPoints, greaterThan(lowSave.totalPoints));
      expect(highSave.multiplier, greaterThan(lowSave.multiplier));
    });

    test('summarizes daily, monthly, and yearly periods accurately', () {
      final txs = [
        Accounts(datatype: 0, amount: 50000, date: '2026-12-10'),
        Accounts(datatype: 1, amount: 1000, date: '2026-12-10'),
        Accounts(datatype: 2, amount: 5000, date: '2026-12-10'),
        Accounts(datatype: 1, amount: 2000, date: '2026-12-01'),
        Accounts(datatype: 0, amount: 40000, date: '2026-06-15'),
      ];

      final daily = VaultGameEngine.summarizePeriod(
        allTransactions: txs,
        timeframe: TrackingTimeframe.daily,
        anchorDate: DateTime(2026, 12, 10),
        dailyBudget: 3000,
      );
      final monthly = VaultGameEngine.summarizePeriod(
        allTransactions: txs,
        timeframe: TrackingTimeframe.monthly,
        anchorDate: DateTime(2026, 12, 10),
        dailyBudget: 3000,
      );
      final yearly = VaultGameEngine.summarizePeriod(
        allTransactions: txs,
        timeframe: TrackingTimeframe.yearly,
        anchorDate: DateTime(2026, 12, 10),
        dailyBudget: 3000,
      );

      expect(daily.spending, 1000);
      expect(daily.vaultSaved, 5000);
      expect(monthly.spending, 3000);
      expect(yearly.income, 90000);
    });
  });
}
