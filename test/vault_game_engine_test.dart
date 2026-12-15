import 'package:flutter_test/flutter_test.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/services/csv_service.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';

void main() {
  group('VaultGameEngine', () {
    test('awards more daily points when the user saves more money', () {
      final date = DateTime(2026, 12, 10);
      final lowSave = VaultGameEngine.evaluateDay(
        date: date,
        dailyBudget: 3000,
        dayItems: [Accounts(datatype: 1, amount: 2500, date: '2026-12-10')],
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
        budgets: BudgetSchedule.flat(3000),
      );
      final monthly = VaultGameEngine.summarizePeriod(
        allTransactions: txs,
        timeframe: TrackingTimeframe.monthly,
        anchorDate: DateTime(2026, 12, 10),
        budgets: BudgetSchedule.flat(3000),
      );
      final yearly = VaultGameEngine.summarizePeriod(
        allTransactions: txs,
        timeframe: TrackingTimeframe.yearly,
        anchorDate: DateTime(2026, 12, 10),
        budgets: BudgetSchedule.flat(3000),
      );

      expect(daily.spending, 1000);
      expect(daily.vaultSaved, 5000);
      expect(monthly.spending, 3000);
      expect(yearly.income, 90000);
    });

    test('a day with no entries earns no points and no saving', () {
      final empty = VaultGameEngine.evaluateDay(
        date: DateTime(2026, 12, 10),
        dayItems: const [],
        dailyBudget: 3000,
      );
      expect(empty.hasActivity, isFalse);
      expect(empty.totalPoints, 0);
      expect(empty.totalSaved, 0);
      expect(empty.budgetRemaining, 3000);
    });

    test('income alone does not score points, streaks or quests', () {
      final txs = [
        Accounts(datatype: 0, amount: 1, date: '2026-12-09'),
        Accounts(datatype: 0, amount: 50000, date: '2026-12-10'),
      ];
      final snapshot = VaultGameEngine.buildSnapshot(
        allTransactions: txs,
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 10),
      );
      expect(snapshot.totalPoints, 0);
      expect(snapshot.currentStreak, 0);
      expect(snapshot.today.hasActivity, isFalse);
      expect(snapshot.today.income, 50000);
      expect(snapshot.today.tierLabel, 'Income only');
      expect(snapshot.dailyQuests.any((q) => q.isCompleted), isFalse);

      final preview = VaultGameEngine.previewPointsDelta(
        todayItems: const [],
        dailyBudget: 3000,
        datatype: 0,
        amount: 50000,
      );
      expect(preview, 0);
    });

    test('income-only days do not earn a period grade', () {
      final summary = VaultGameEngine.summarizePeriod(
        allTransactions: [
          Accounts(datatype: 0, amount: 5000, date: '2026-12-03'),
          Accounts(datatype: 0, amount: 5000, date: '2026-12-04'),
        ],
        timeframe: TrackingTimeframe.monthly,
        anchorDate: DateTime(2026, 12, 10),
        budgets: BudgetSchedule.flat(3000),
      );
      expect(summary.income, 10000);
      expect(summary.activeDays, 0);
      expect(summary.grade, VaultGameEngine.noGrade);
    });

    test('period trend buckets days and months with their budgets', () {
      final txs = [
        Accounts(datatype: 1, amount: 400, date: '2026-12-05'),
        Accounts(datatype: 1, amount: 3500, date: '2026-12-05'),
        Accounts(datatype: 0, amount: 9000, date: '2026-12-05'),
        Accounts(datatype: 2, amount: 700, date: '2026-11-30'),
      ];
      final budgets = BudgetSchedule.flat(3000);

      final month = VaultGameEngine.periodTrend(
        allTransactions: txs,
        timeframe: TrackingTimeframe.monthly,
        anchorDate: DateTime(2026, 12, 10),
        budgets: budgets,
      );
      expect(month.length, 31);
      expect(month[4].spending, 3900);
      expect(month[4].income, 9000);
      expect(month[4].overBudget, isTrue);
      expect(month[0].budget, 3000);

      final year = VaultGameEngine.periodTrend(
        allTransactions: txs,
        timeframe: TrackingTimeframe.yearly,
        anchorDate: DateTime(2026, 12, 10),
        budgets: budgets,
      );
      expect(year.length, 12);
      expect(year[10].vaultSaved, 700);
      expect(year[10].budget, 30 * 3000);
      expect(year[11].spending, 3900);
      expect(year[11].overBudget, isFalse);

      final week = VaultGameEngine.periodTrend(
        allTransactions: txs,
        timeframe: TrackingTimeframe.daily,
        anchorDate: DateTime(2026, 12, 2),
        budgets: budgets,
      );
      expect(week.length, 7);
      expect(week.first.start, DateTime(2026, 11, 26));
      expect(week.last.start, DateTime(2026, 12, 2));
      expect(week[4].vaultSaved, 700);
    });

    test('badges report progress toward unlocking', () {
      final snapshot = VaultGameEngine.buildSnapshot(
        allTransactions: [
          Accounts(datatype: 1, amount: 100, date: '2026-12-09'),
          Accounts(datatype: 1, amount: 100, date: '2026-12-10'),
        ],
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 10),
      );
      final onARoll = snapshot.badges.firstWhere((b) => b.id == 'streak_3');
      expect(onARoll.unlocked, isFalse);
      expect(onARoll.progressText, '2/3 days');
      expect(onARoll.progress, closeTo(2 / 3, 1e-9));
      final first = snapshot.badges.firstWhere((b) => b.id == 'first_log');
      expect(first.unlocked, isTrue);
      expect(first.progress, 1);
      expect(snapshot.daysCheckedIn, 2);
      expect(VaultGameEngine.vaultTierForLevel(1), 'Wooden Chest');
      expect(VaultGameEngine.vaultTierForLevel(10), 'Golden Treasury');
    });

    test('nothing logged today: no points, no completable quests', () {
      final snapshot = VaultGameEngine.buildSnapshot(
        allTransactions: const [],
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 10),
      );
      expect(snapshot.totalPoints, 0);
      expect(snapshot.today.totalPoints, 0);
      expect(snapshot.dailyQuests.any((q) => q.isCompleted), isFalse);
    });

    test('changing the budget does not rewrite earlier days', () {
      final txs = [
        Accounts(datatype: 1, amount: 1000, date: '2026-12-01'),
        Accounts(datatype: 1, amount: 1000, date: '2026-12-10'),
      ];
      final before = VaultGameEngine.buildSnapshot(
        allTransactions: [txs.first],
        budgets: BudgetSchedule({'2026-12-01': 3000}),
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 9),
      );
      // Budget cut to 1500 on Dec 10: Dec 1 must still be scored at 3000.
      final schedule = BudgetSchedule({'2026-12-01': 3000, '2026-12-10': 1500});
      expect(schedule.budgetOn(DateTime(2026, 11, 20)), 3000);
      expect(schedule.budgetOn(DateTime(2026, 12, 9)), 3000);
      expect(schedule.budgetOn(DateTime(2026, 12, 11)), 1500);

      final after = VaultGameEngine.buildSnapshot(
        allTransactions: txs,
        budgets: schedule,
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 10),
      );
      final dec10 = VaultGameEngine.evaluateDay(
        date: DateTime(2026, 12, 10),
        dayItems: [txs.last],
        dailyBudget: 1500,
      );
      // Only Dec 10 is in a 1-day streak (Dec 1 is not adjacent), so no
      // streak bonus applies.
      expect(after.totalPoints, before.totalPoints + dec10.totalPoints);
    });

    test('claimed quest rewards come from the quest catalog', () {
      final today = DateTime(2026, 12, 10);
      final txs = [Accounts(datatype: 1, amount: 100, date: '2026-12-10')];
      final base = VaultGameEngine.buildSnapshot(
        allTransactions: txs,
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {},
        nowOverride: today,
      );
      final claimed = VaultGameEngine.buildSnapshot(
        allTransactions: txs,
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {'2026-12-10:log_today', '2026-12-09:save_40_pct'},
        nowOverride: today,
      );
      final reward = {
        for (final q in VaultGameEngine.questCatalog) q.id: q.rewardPoints,
      };
      expect(
        claimed.totalPoints - base.totalPoints,
        reward['log_today']! + reward['save_40_pct']!,
      );
    });

    test('streak stays alive while today has no entries yet', () {
      final txs = [
        Accounts(datatype: 1, amount: 100, date: '2026-12-08'),
        Accounts(datatype: 1, amount: 100, date: '2026-12-09'),
      ];
      final snapshot = VaultGameEngine.buildSnapshot(
        allTransactions: txs,
        budgets: BudgetSchedule.flat(3000),
        claimedQuests: const {},
        nowOverride: DateTime(2026, 12, 10),
      );
      expect(snapshot.currentStreak, 2);
    });

    test('a period with no entries has no grade', () {
      final summary = VaultGameEngine.summarizePeriod(
        allTransactions: const [],
        timeframe: TrackingTimeframe.daily,
        anchorDate: DateTime(2026, 12, 10),
        budgets: BudgetSchedule.flat(3000),
      );
      expect(summary.grade, VaultGameEngine.noGrade);
      expect(summary.pointsEarned, 0);
    });
  });

  group('CsvService', () {
    test(
      'exports and re-imports transactions preserving commas and quotes',
      () {
        final original = [
          Accounts(
            datatype: 1,
            email: 'player@vaultquest.local',
            date: '2026-12-10',
            category: 0,
            amount: 450,
            memo: 'Coffee, "latte" & snack',
          ),
          Accounts(
            datatype: 2,
            email: 'player@vaultquest.local',
            date: '2026-12-10',
            category: 7,
            amount: 2000,
            memo: 'Daily Vault Save',
          ),
        ];

        final csv = CsvService.exportTransactions(original);
        final parsed = CsvService.parseTransactions(
          '$csv\nbad-date,Spending,Food,100,skip me',
          email: 'player@vaultquest.local',
        );

        expect(parsed.items.length, 2);
        expect(parsed.skippedRows, 1);
        expect(parsed.items[0].amount, 450);
        expect(parsed.items[0].memo, 'Coffee, "latte" & snack');
        expect(parsed.items[1].datatype, 2);
        expect(parsed.items[1].amount, 2000);
      },
    );

    test('income keeps its own category through export and import', () {
      final original = [
        Accounts(
          datatype: 0,
          email: 'player@vaultquest.local',
          date: '2026-12-10',
          category: 3,
          amount: 12000,
          memo: 'Logo job',
        ),
      ];

      final csv = CsvService.exportTransactions(original);
      expect(csv, contains('Freelance'));

      final parsed = CsvService.parseTransactions(
        '$csv\n2026-12-11,Income,Salary,50000,Payday',
        email: 'player@vaultquest.local',
      );
      expect(parsed.items.length, 2);
      expect(parsed.items[0].datatype, 0);
      expect(parsed.items[0].category, 3);
      expect(parsed.items[1].category, 0);
      expect(CsvService.parseCategory('Transport', datatype: 1), 1);
    });
  });
}
