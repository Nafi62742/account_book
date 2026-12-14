import 'dart:math';

import 'package:intl/intl.dart';
import 'package:vault_quest/data/models/accounts.dart';

enum TrackingTimeframe { daily, monthly, yearly }

/// The daily spending limit over time.
///
/// Each entry maps a `yyyy-MM-dd` day key to the budget that took effect on
/// that day. A day uses the most recent entry on or before it, and days before
/// the first entry use the first entry, so changing the budget today never
/// rewrites the points already earned on earlier days.
class BudgetSchedule {
  BudgetSchedule(Map<String, double> changes, {this.fallback = 3000})
    : _keys = (changes.keys.toList()..sort()),
      _changes = Map<String, double>.unmodifiable(changes);

  /// The same budget on every day.
  BudgetSchedule.flat(double budget)
    : _keys = const [],
      _changes = const {},
      fallback = budget;

  final List<String> _keys;
  final Map<String, double> _changes;

  /// Budget used when no change has been recorded.
  final double fallback;

  double budgetOn(DateTime date) {
    if (_keys.isEmpty) return fallback;
    final key = VaultGameEngine.dayKey(date);
    String chosen = _keys.first;
    for (final k in _keys) {
      if (k.compareTo(key) > 0) break;
      chosen = k;
    }
    return _changes[chosen] ?? fallback;
  }
}

/// A daily quest's fixed definition. [VaultGameEngine.questCatalog] is the
/// single source of quest rewards, used both to list today's quests and to
/// add up the rewards of quests claimed on earlier days.
class QuestDefinition {
  final String id;
  final String title;
  final String subtitle;
  final int rewardPoints;

  const QuestDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rewardPoints,
  });
}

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

  /// Whether anything was logged on this day. Days without entries earn no
  /// points and count as saving nothing.
  final bool hasActivity;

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
    required this.hasActivity,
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

  static const List<QuestDefinition> questCatalog = [
    QuestDefinition(
      id: 'log_today',
      title: 'Daily Check-In',
      subtitle: 'Log at least 1 entry today',
      rewardPoints: 30,
    ),
    QuestDefinition(
      id: 'under_budget',
      title: 'Guard Your Budget',
      subtitle: 'Log today and stay within today\'s spending limit',
      rewardPoints: 60,
    ),
    QuestDefinition(
      id: 'vault_deposit',
      title: 'Feed the Vault',
      subtitle: 'Add a Vault Save entry today',
      rewardPoints: 80,
    ),
    QuestDefinition(
      id: 'save_40_pct',
      title: 'Super Saver',
      subtitle: 'Save 40%+ of today\'s budget',
      rewardPoints: 100,
    ),
  ];

  static final Map<String, int> _questRewards = {
    for (final q in questCatalog) q.id: q.rewardPoints,
  };

  /// Reward for a stored claim key (`yyyy-MM-dd:questId`), or 0 if unknown.
  static int rewardForClaimKey(String claimKey) {
    final sep = claimKey.lastIndexOf(':');
    if (sep == -1) return 0;
    return _questRewards[claimKey.substring(sep + 1)] ?? 0;
  }

  static double _spendingOf(List<Accounts> items) => items
      .where((e) => e.datatype == 1)
      .fold<double>(0, (s, e) => s + (e.amount ?? 0));

  static String dayKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static DateTime _stripTime(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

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

    final hasActivity = dayItems.isNotEmpty;
    final budgetRemaining = max(0.0, dailyBudget - spending);
    // Nothing logged means nothing saved: an untouched budget is not a saving
    // until the player actually checks in.
    final totalSaved = hasActivity ? budgetRemaining + vaultDeposit : 0.0;
    final savingRate = dailyBudget > 0 ? (totalSaved / dailyBudget) : 0.0;

    double multiplier = 1.0;
    String tierLabel = hasActivity ? 'Starter' : 'No entries yet';

    // With no entries totalSaved and savingRate are 0, so no tier applies and
    // the day earns 0 points.
    if (hasActivity && spending == 0) {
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
      hasActivity: hasActivity,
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
    required BudgetSchedule budgets,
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

    bool underBudgetOn(String key) {
      final items = byDay[key];
      if (items == null || items.isEmpty) return false;
      return _spendingOf(items) <= budgets.budgetOn(DateTime.parse(key));
    }

    // Streaks count consecutive logged days spent within that day's budget.
    // Only days with entries are considered.
    final sortedKeys = byDay.keys.toList()..sort();
    int bestStreak = 0;
    int running = 0;
    DateTime? prevDate;

    for (final key in sortedKeys) {
      final dt = DateTime.parse(key);
      if (underBudgetOn(key)) {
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

    // Current streak. If nothing is logged today yet, the streak is still alive
    // and is counted up to yesterday.
    int currentStreak = 0;
    DateTime cursor = byDay.containsKey(todayKeyStr)
        ? now
        : now.subtract(const Duration(days: 1));
    while (underBudgetOn(dayKey(cursor))) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    if (currentStreak > bestStreak) bestStreak = currentStreak;
    final streakTiers = min(5, currentStreak ~/ 3);
    final streakMultiplier = 1.0 + (streakTiers * 0.10);
    final streakShields = bestStreak ~/ 7;

    int totalPoints = 0;
    double monthSaved = 0;
    double yearSaved = 0;
    double bestSingleDaySaved = 0;

    for (final key in sortedKeys) {
      final dt = DateTime.parse(key);
      final breakdown = evaluateDay(
        date: dt,
        dayItems: byDay[key]!,
        dailyBudget: budgets.budgetOn(dt),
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
    }

    final todayItems = byDay[todayKeyStr] ?? const <Accounts>[];
    final todayBreakdown = evaluateDay(
      date: now,
      dayItems: todayItems,
      dailyBudget: budgets.budgetOn(now),
      streakMultiplier: streakMultiplier,
    );

    // Daily quests for today. Every quest needs at least one entry today, so
    // none can be completed (or claimed) without logging.
    bool questDone(String id) {
      if (!todayBreakdown.hasActivity) return false;
      switch (id) {
        case 'log_today':
          return true;
        case 'under_budget':
          return todayBreakdown.isUnderBudget;
        case 'vault_deposit':
          return todayBreakdown.vaultDeposit > 0;
        case 'save_40_pct':
          return todayBreakdown.savingRate >= 0.40;
        default:
          return false;
      }
    }

    final dailyQuests = questCatalog.map((q) {
      final key = '$todayKeyStr:${q.id}';
      return DailyQuest(
        id: q.id,
        claimKey: key,
        title: q.title,
        subtitle: q.subtitle,
        rewardPoints: q.rewardPoints,
        isCompleted: questDone(q.id),
        isClaimed: claimedQuests.contains(key),
      );
    }).toList();

    // Add bonus points for all claimed quests (today + historical)
    for (final claimedKey in claimedQuests) {
      totalPoints += rewardForClaimKey(claimedKey);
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

  /// Grade shown when a period has no logged days.
  static const String noGrade = '–';

  static PeriodSummary summarizePeriod({
    required List<Accounts> allTransactions,
    required TrackingTimeframe timeframe,
    required DateTime anchorDate,
    required BudgetSchedule budgets,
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
    }).toList()..sort((a, b) => (b.date ?? '').compareTo(a.date ?? ''));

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

    int pointsEarned = 0;
    int underBudgetDays = 0;
    for (final entry in byDay.entries) {
      final day = DateTime.parse(entry.key);
      final b = evaluateDay(
        date: day,
        dayItems: entry.value,
        dailyBudget: budgets.budgetOn(day),
      );
      pointsEarned += b.totalPoints;
      if (b.isUnderBudget) underBudgetDays++;
    }

    final activeDays = byDay.length;
    final String grade;
    if (activeDays == 0) {
      grade = noGrade;
    } else {
      final ratio = underBudgetDays / activeDays;
      grade = ratio >= 0.90
          ? 'S'
          : ratio >= 0.75
          ? 'A'
          : ratio >= 0.50
          ? 'B'
          : 'C';
    }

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
