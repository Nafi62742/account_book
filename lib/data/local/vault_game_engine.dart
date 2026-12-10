import 'dart:math';

import 'package:intl/intl.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';

enum TrackingTimeframe { daily, monthly, yearly }

class DailySavingBreakdown {
  final DateTime date;
  final double dailyBudget;
  final double income;
  final double spending;
  final double vaultDeposit;
  final double budgetRemaining;
  final double totalSaved;
  final double savingRate;
  final double multiplier;
  final String tierLabel;
  final int basePoints;
  final int totalPoints;
  final bool isUnderBudget;

  const DailySavingBreakdown({
    required this.date,
    required this.dailyBudget,
    required this.income,
    required this.spending,
    required this.vaultDeposit,
    required this.budgetRemaining,
    required this.totalSaved,
    required this.savingRate,
    required this.multiplier,
    required this.tierLabel,
    required this.basePoints,
    required this.totalPoints,
    required this.isUnderBudget,
  });
}

class PeriodSummary {
  final TrackingTimeframe timeframe;
  final DateTime anchorDate;
  final double income;
  final double spending;
  final double vaultSaved;
  final double netBalance;
  final int pointsEarned;
  final int activeDays;
  final int underBudgetDays;
  final String grade;
  final List<Accounts> transactions;

  const PeriodSummary({
    required this.timeframe,
    required this.anchorDate,
    required this.income,
    required this.spending,
    required this.vaultSaved,
    required this.netBalance,
    required this.pointsEarned,
    required this.activeDays,
    required this.underBudgetDays,
    required this.grade,
    required this.transactions,
  });
}

class DailyQuest {
  final String id;
  final String claimKey;
  final String title;
  final String subtitle;
  final int rewardPoints;
  final bool isCompleted;
  final bool isClaimed;

  const DailyQuest({
    required this.id,
    required this.claimKey,
    required this.title,
    required this.subtitle,
    required this.rewardPoints,
    required this.isCompleted,
    required this.isClaimed,
  });
}

class VaultBadge {
  final String id;
  final String title;
  final String description;
  final bool unlocked;

  const VaultBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.unlocked,
  });
}

class VaultGameSnapshot {
  final int totalPoints;
  final int level;
  final int pointsInCurrentLevel;
  final int pointsPerLevel;
  final double levelProgress;
  final String vaultTierName;
  final int currentStreak;
  final int bestStreak;
  final int streakShields;
  final double streakMultiplier;
  final DailySavingBreakdown today;
  final double todaySaved;
  final double monthSaved;
  final double yearSaved;
  final List<DailyQuest> dailyQuests;
  final List<VaultBadge> badges;

  const VaultGameSnapshot({
    required this.totalPoints,
    required this.level,
    required this.pointsInCurrentLevel,
    required this.pointsPerLevel,
    required this.levelProgress,
    required this.vaultTierName,
    required this.currentStreak,
    required this.bestStreak,
    required this.streakShields,
    required this.streakMultiplier,
    required this.today,
    required this.todaySaved,
    required this.monthSaved,
    required this.yearSaved,
    required this.dailyQuests,
    required this.badges,
  });
}

class VaultGameEngine {
  static const int pointsPerLevel = 500;

  static String dayKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static DateTime _stripTime(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DailySavingBreakdown evaluateDay({
    required DateTime date,
    required List<Accounts> dayItems,
    required double dailyBudget,
    double streakMultiplier = 1.0,
  }) {
    double income = 0;
    double spending = 0;
    double vaultDeposit = 0;

    for (final item in dayItems) {
      final amt = (item.amount ?? 0).toDouble();
      if (item.datatype == 0) {
        income += amt;
      } else if (item.datatype == 1) {
        spending += amt;
      } else if (item.datatype == 2) {
        vaultDeposit += amt;
      }
    }

    final budgetRemaining = max(0.0, dailyBudget - spending);
    final totalSaved = budgetRemaining + vaultDeposit;
    final savingRate = dailyBudget > 0 ? (totalSaved / dailyBudget) : 0.0;

    double multiplier = 1.0;
    String tierLabel = 'Starter';

    if (spending == 0 && (vaultDeposit > 0 || income > 0 || dayItems.isEmpty)) {
      multiplier = 2.5;
      tierLabel = 'No-Spend Hero';
    } else if (savingRate >= 0.60) {
      multiplier = 2.0;
      tierLabel = 'Gold Saver';
    } else if (savingRate >= 0.40) {
      multiplier = 1.5;
      tierLabel = 'Silver Saver';
    } else if (savingRate >= 0.20) {
      multiplier = 1.25;
      tierLabel = 'Bronze Saver';
    }

    // Proportional to amount saved: 1 base point per 10 units saved
    final basePoints = (totalSaved / 10.0).round();
    final totalPoints = (basePoints * multiplier * streakMultiplier).round();

    return DailySavingBreakdown(
      date: _stripTime(date),
      dailyBudget: dailyBudget,
      income: income,
      spending: spending,
      vaultDeposit: vaultDeposit,
      budgetRemaining: budgetRemaining,
      totalSaved: totalSaved,
      savingRate: savingRate,
      multiplier: multiplier,
      tierLabel: tierLabel,
      basePoints: basePoints,
      totalPoints: totalPoints,
      isUnderBudget: spending <= dailyBudget,
    );
  }

  /// Estimates how many points a user gains (or loses from today's projection)
  /// if they add a new transaction right now.
  static int previewPointsDelta({
    required List<Accounts> todayItems,
    required double dailyBudget,
    required int datatype,
    required int amount,
    double streakMultiplier = 1.0,
  }) {
    if (amount <= 0) return 0;
    final now = _stripTime(DateTime.now());
    final before = evaluateDay(
      date: now,
      dayItems: todayItems,
      dailyBudget: dailyBudget,
      streakMultiplier: streakMultiplier,
    );
    final simulated = List<Accounts>.from(todayItems)
      ..add(Accounts(datatype: datatype, amount: amount, date: dayKey(now)));
    final after = evaluateDay(
      date: now,
      dayItems: simulated,
      dailyBudget: dailyBudget,
      streakMultiplier: streakMultiplier,
    );
    return after.totalPoints - before.totalPoints;
  }

  static VaultGameSnapshot buildSnapshot({
    required List<Accounts> allTransactions,
    required double dailyBudget,
    required Set<String> claimedQuests,
    DateTime? nowOverride,
  }) {
    final now = _stripTime(nowOverride ?? DateTime.now());
    final todayKeyStr = dayKey(now);

    final byDay = <String, List<Accounts>>{};
    for (final tx in allTransactions) {
      final parsed = DateTime.tryParse(tx.date ?? '');
      if (parsed == null) continue;
      final key = dayKey(parsed);
      byDay.putIfAbsent(key, () => []).add(tx);
    }

    // Ensure today is always evaluated
    byDay.putIfAbsent(todayKeyStr, () => []);

    // Calculate streaks across days where user stayed under budget
    final sortedKeys = byDay.keys.toList()..sort();
    int bestStreak = 0;
    int running = 0;
    DateTime? prevDate;

    for (final key in sortedKeys) {
      final dt = DateTime.parse(key);
      final items = byDay[key]!;
      final daySpend = items
          .where((e) => e.datatype == 1)
          .fold<double>(0, (s, e) => s + (e.amount ?? 0));
      final under = daySpend <= dailyBudget;

      if (under) {
        if (prevDate != null && dt.difference(prevDate).inDays == 1) {
          running++;
        } else {
          running = 1;
        }
        if (running > bestStreak) bestStreak = running;
      } else {
        running = 0;
      }
      prevDate = dt;
    }

    // Current streak ending today
    int currentStreak = 0;
    DateTime cursor = now;
    while (true) {
      final key = dayKey(cursor);
      if (!byDay.containsKey(key)) break;
      final items = byDay[key]!;
      final daySpend = items
          .where((e) => e.datatype == 1)
          .fold<double>(0, (s, e) => s + (e.amount ?? 0));
      if (daySpend <= dailyBudget) {
        currentStreak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    if (currentStreak > bestStreak) bestStreak = currentStreak;
    final streakTiers = min(5, currentStreak ~/ 3);
    final streakMultiplier = 1.0 + (streakTiers * 0.10);
    final streakShields = bestStreak ~/ 7;

    int totalPoints = 0;
    double monthSaved = 0;
    double yearSaved = 0;
    double bestSingleDaySaved = 0;
    late DailySavingBreakdown todayBreakdown;

    for (final key in sortedKeys) {
      final dt = DateTime.parse(key);
      final breakdown = evaluateDay(
        date: dt,
        dayItems: byDay[key]!,
        dailyBudget: dailyBudget,
        streakMultiplier: key == todayKeyStr ? streakMultiplier : 1.0,
      );
      totalPoints += breakdown.totalPoints;
      if (breakdown.totalSaved > bestSingleDaySaved) {
        bestSingleDaySaved = breakdown.totalSaved;
      }
      if (dt.year == now.year) {
        yearSaved += breakdown.totalSaved;
        if (dt.month == now.month) {
          monthSaved += breakdown.totalSaved;
        }
      }
      if (key == todayKeyStr) {
        todayBreakdown = breakdown;
      }
    }

    // Daily quests for today
    final todayItems = byDay[todayKeyStr] ?? const <Accounts>[];
    final questDefs = <({
      String id,
      String title,
      String subtitle,
      int reward,
      bool done,
    })>[
      (
        id: 'log_today',
        title: 'Daily Check-In',
        subtitle: 'Log at least 1 entry today',
        reward: 30,
        done: todayItems.isNotEmpty,
      ),
      (
        id: 'under_budget',
        title: 'Guard Your Budget',
        subtitle: 'Stay within today\'s spending limit',
        reward: 60,
        done: todayBreakdown.isUnderBudget,
      ),
      (
        id: 'vault_deposit',
        title: 'Feed the Vault',
        subtitle: 'Add a Vault Save entry today',
        reward: 80,
        done: todayBreakdown.vaultDeposit > 0,
      ),
      (
        id: 'save_40_pct',
        title: 'Super Saver',
        subtitle: 'Save 40%+ of today\'s budget',
        reward: 100,
        done: todayBreakdown.savingRate >= 0.40,
      ),
    ];

    final dailyQuests = questDefs.map((q) {
      final key = '$todayKeyStr:${q.id}';
      final claimed = claimedQuests.contains(key);
      return DailyQuest(
        id: q.id,
        claimKey: key,
        title: q.title,
        subtitle: q.subtitle,
        rewardPoints: q.reward,
        isCompleted: q.done,
        isClaimed: claimed,
      );
    }).toList();

    // Add bonus points for all claimed quests (today + historical)
    for (final claimedKey in claimedQuests) {
      if (claimedKey.endsWith(':log_today')) {
        totalPoints += 30;
      } else if (claimedKey.endsWith(':under_budget')) {
        totalPoints += 60;
      } else if (claimedKey.endsWith(':vault_deposit')) {
        totalPoints += 80;
      } else if (claimedKey.endsWith(':save_40_pct')) {
        totalPoints += 100;
      }
    }

    final level = (totalPoints ~/ pointsPerLevel) + 1;
    final pointsInLevel = totalPoints % pointsPerLevel;
    final levelProgress = pointsInLevel / pointsPerLevel;
    final tierName = vaultTierForLevel(level);

    final hasVaultSave = allTransactions.any((t) => t.datatype == 2);
    final badges = <VaultBadge>[
      VaultBadge(
        id: 'first_log',
        title: 'First Step',
        description: 'Log your first transaction',
        unlocked: allTransactions.isNotEmpty,
      ),
      VaultBadge(
        id: 'first_vault',
        title: 'Vault Builder',
        description: 'Make your first Vault Save',
        unlocked: hasVaultSave,
      ),
      VaultBadge(
        id: 'daily_saver',
        title: 'Smart Saver',
        description: 'Save 500+ in a single day',
        unlocked: bestSingleDaySaved >= 500,
      ),
      VaultBadge(
        id: 'streak_3',
        title: 'On a Roll',
        description: 'Reach a 3-day saving streak',
        unlocked: bestStreak >= 3,
      ),
      VaultBadge(
        id: 'streak_7',
        title: 'Iron Discipline',
        description: 'Reach a 7-day saving streak',
        unlocked: bestStreak >= 7,
      ),
      VaultBadge(
        id: 'pts_1000',
        title: 'Point Hunter',
        description: 'Earn 1,000+ Vault Points',
        unlocked: totalPoints >= 1000,
      ),
      VaultBadge(
        id: 'pts_5000',
        title: 'Vault Master',
        description: 'Earn 5,000+ Vault Points',
        unlocked: totalPoints >= 5000,
      ),
      VaultBadge(
        id: 'month_10k',
        title: 'Monthly Champion',
        description: 'Save 10,000+ in a single month',
        unlocked: monthSaved >= 10000,
      ),
    ];

    return VaultGameSnapshot(
      totalPoints: totalPoints,
      level: level,
      pointsInCurrentLevel: pointsInLevel,
      pointsPerLevel: pointsPerLevel,
      levelProgress: levelProgress,
      vaultTierName: tierName,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      streakShields: streakShields,
      streakMultiplier: streakMultiplier,
      today: todayBreakdown,
      todaySaved: todayBreakdown.totalSaved,
      monthSaved: monthSaved,
      yearSaved: yearSaved,
      dailyQuests: dailyQuests,
      badges: badges,
    );
  }

  static String vaultTierForLevel(int level) {
    if (level >= 15) return 'Diamond Vault';
    if (level >= 10) return 'Golden Treasury';
    if (level >= 6) return 'Silver Vault';
    if (level >= 3) return 'Iron Safe';
    return 'Wooden Chest';
  }

  static PeriodSummary summarizePeriod({
    required List<Accounts> allTransactions,
    required TrackingTimeframe timeframe,
    required DateTime anchorDate,
    required double dailyBudget,
  }) {
    final anchor = _stripTime(anchorDate);
    final filtered = allTransactions.where((tx) {
      final parsed = DateTime.tryParse(tx.date ?? '');
      if (parsed == null) return false;
      switch (timeframe) {
        case TrackingTimeframe.daily:
          return parsed.year == anchor.year &&
              parsed.month == anchor.month &&
              parsed.day == anchor.day;
        case TrackingTimeframe.monthly:
          return parsed.year == anchor.year && parsed.month == anchor.month;
        case TrackingTimeframe.yearly:
          return parsed.year == anchor.year;
      }
    }).toList()
      ..sort((a, b) => (b.date ?? '').compareTo(a.date ?? ''));

    double income = 0;
    double spending = 0;
    double vaultSaved = 0;
    final byDay = <String, List<Accounts>>{};

    for (final tx in filtered) {
      final amt = (tx.amount ?? 0).toDouble();
      if (tx.datatype == 0) {
        income += amt;
      } else if (tx.datatype == 1) {
        spending += amt;
      } else if (tx.datatype == 2) {
        vaultSaved += amt;
      }
      final parsed = DateTime.tryParse(tx.date ?? '');
      if (parsed != null) {
        byDay.putIfAbsent(dayKey(parsed), () => []).add(tx);
      }
    }

    if (timeframe == TrackingTimeframe.daily && byDay.isEmpty) {
      byDay[dayKey(anchor)] = [];
    }

    int pointsEarned = 0;
    int underBudgetDays = 0;
    for (final entry in byDay.entries) {
      final b = evaluateDay(
        date: DateTime.parse(entry.key),
        dayItems: entry.value,
        dailyBudget: dailyBudget,
      );
      pointsEarned += b.totalPoints;
      if (b.isUnderBudget) underBudgetDays++;
    }

    final activeDays = byDay.length;
    final ratio = activeDays > 0 ? underBudgetDays / activeDays : 1.0;
    final grade = ratio >= 0.90
        ? 'S'
        : ratio >= 0.75
            ? 'A'
            : ratio >= 0.50
                ? 'B'
                : 'C';

    return PeriodSummary(
      timeframe: timeframe,
      anchorDate: anchor,
      income: income,
      spending: spending,
      vaultSaved: vaultSaved,
      netBalance: income - spending,
      pointsEarned: pointsEarned,
      activeDays: activeDays,
      underBudgetDays: underBudgetDays,
      grade: grade,
      transactions: filtered,
    );
  }
}
