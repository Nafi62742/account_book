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

  /// Whether a Spending or Vault Save entry was logged on this day. Days
  /// without one (including income-only days) earn no points and count as
  /// saving nothing.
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

  /// How far along the player is, 0 to 1 (1 once unlocked).
  final double progress;

  /// Progress in words, e.g. "2/3 days". Empty when there is nothing to count.
  final String progressText;

  const VaultBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.unlocked,
    this.progress = 0,
    this.progressText = '',
  });
}

/// One bar of a trend chart: a day, or a month in the yearly view.
class PeriodBucket {
  final DateTime start;
  final int days;
  final double budget;
  double income = 0;
  double spending = 0;
  double vaultSaved = 0;

  PeriodBucket({required this.start, required this.days, required this.budget});

  bool get overBudget => spending > budget;
}

/// A step on the vault tier ladder, reached at [minLevel].
class VaultTier {
  final int minLevel;
  final String name;

  const VaultTier(this.minLevel, this.name);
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

  /// Most saved on any single day.
  final double bestSingleDaySaved;

  /// Days with at least one Spending or Vault Save entry.
  final int daysCheckedIn;

  /// Sum of every Vault Save entry ever made.
  final double lifetimeVaultSaved;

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
    this.bestSingleDaySaved = 0,
    this.daysCheckedIn = 0,
    this.lifetimeVaultSaved = 0,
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

  /// Whether an entry counts as checking in for the day. Only Spending and
  /// Vault Save entries do: income is tracked but earns no points, so a day
  /// with nothing but income is scored like a day with no entries.
  static bool countsAsCheckIn(Accounts e) => e.datatype == 1 || e.datatype == 2;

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

    final hasActivity = dayItems.any(countsAsCheckIn);
    final budgetRemaining = max(0.0, dailyBudget - spending);
    // Nothing logged means nothing saved: an untouched budget is not a saving
    // until the player actually checks in.
    final totalSaved = hasActivity ? budgetRemaining + vaultDeposit : 0.0;
    final savingRate = dailyBudget > 0 ? (totalSaved / dailyBudget) : 0.0;

    double multiplier = 1.0;
    String tierLabel = hasActivity
        ? 'Starter'
        : dayItems.isEmpty
        ? 'No entries yet'
        : 'Income only';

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
      if (items == null || !items.any(countsAsCheckIn)) return false;
      return _spendingOf(items) <= budgets.budgetOn(DateTime.parse(key));
    }

    // Streaks count consecutive logged days spent within that day's budget.
    // Only days with a Spending or Vault Save entry are considered.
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
    final checkedInToday = (byDay[todayKeyStr] ?? const <Accounts>[]).any(
      countsAsCheckIn,
    );
    DateTime cursor = checkedInToday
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
    int daysCheckedIn = 0;
    double lifetimeVaultSaved = 0;

    for (final key in sortedKeys) {
      final dt = DateTime.parse(key);
      final breakdown = evaluateDay(
        date: dt,
        dayItems: byDay[key]!,
        dailyBudget: budgets.budgetOn(dt),
        streakMultiplier: key == todayKeyStr ? streakMultiplier : 1.0,
      );
      totalPoints += breakdown.totalPoints;
      if (breakdown.hasActivity) daysCheckedIn++;
      lifetimeVaultSaved += breakdown.vaultDeposit;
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

    // Daily quests for today. Every quest needs a Spending or Vault Save entry
    // today (income alone does not count), so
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
    double ratio(num value, num goal) =>
        goal <= 0 ? 1 : (value / goal).clamp(0, 1).toDouble();
    String count(num value, num goal, [String unit = '']) {
      final shown = min(value, goal);
      return '${_compact(shown)}/${_compact(goal)}$unit';
    }

    VaultBadge badge(
      String id,
      String title,
      String description, {
      required num value,
      required num goal,
      String unit = '',
      bool showCount = true,
    }) => VaultBadge(
      id: id,
      title: title,
      description: description,
      unlocked: value >= goal,
      progress: ratio(value, goal),
      progressText: showCount ? count(value, goal, unit) : '',
    );

    final badges = <VaultBadge>[
      badge(
        'first_log',
        'First Step',
        'Log your first transaction',
        value: allTransactions.length,
        goal: 1,
        showCount: false,
      ),
      badge(
        'first_vault',
        'Vault Builder',
        'Make your first Vault Save',
        value: hasVaultSave ? 1 : 0,
        goal: 1,
        showCount: false,
      ),
      badge(
        'daily_saver',
        'Smart Saver',
        'Save 500+ in a single day',
        value: bestSingleDaySaved,
        goal: 500,
      ),
      badge(
        'streak_3',
        'On a Roll',
        'Reach a 3-day saving streak',
        value: bestStreak,
        goal: 3,
        unit: ' days',
      ),
      badge(
        'streak_7',
        'Iron Discipline',
        'Reach a 7-day saving streak',
        value: bestStreak,
        goal: 7,
        unit: ' days',
      ),
      badge(
        'pts_1000',
        'Point Hunter',
        'Earn 1,000+ Vault Points',
        value: totalPoints,
        goal: 1000,
        unit: ' pts',
      ),
      badge(
        'pts_5000',
        'Vault Master',
        'Earn 5,000+ Vault Points',
        value: totalPoints,
        goal: 5000,
        unit: ' pts',
      ),
      badge(
        'month_10k',
        'Monthly Champion',
        'Save 10,000+ in a single month',
        value: monthSaved,
        goal: 10000,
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
      bestSingleDaySaved: bestSingleDaySaved,
      daysCheckedIn: daysCheckedIn,
      lifetimeVaultSaved: lifetimeVaultSaved,
    );
  }

  static String _compact(num v) {
    final n = v.round();
    if (n >= 1000 && n % 100 == 0) {
      final k = n / 1000;
      return '${k == k.roundToDouble() ? k.toInt() : k.toStringAsFixed(1)}k';
    }
    return '$n';
  }

  /// Buckets for a trend chart of the period around [anchorDate]:
  /// the 7 days ending on it (daily), every day of its month (monthly), or
  /// every month of its year (yearly). Each bucket's budget is the sum of the
  /// daily budgets of its days.
  static List<PeriodBucket> periodTrend({
    required List<Accounts> allTransactions,
    required TrackingTimeframe timeframe,
    required DateTime anchorDate,
    required BudgetSchedule budgets,
  }) {
    final anchor = _stripTime(anchorDate);
    final List<DateTime> starts;
    final List<int> lengths;
    switch (timeframe) {
      case TrackingTimeframe.daily:
        starts = [
          for (var i = 6; i >= 0; i--)
            DateTime(anchor.year, anchor.month, anchor.day - i),
        ];
        lengths = List.filled(7, 1);
      case TrackingTimeframe.monthly:
        final days = DateTime(anchor.year, anchor.month + 1, 0).day;
        starts = [
          for (var d = 1; d <= days; d++)
            DateTime(anchor.year, anchor.month, d),
        ];
        lengths = List.filled(days, 1);
      case TrackingTimeframe.yearly:
        starts = [for (var m = 1; m <= 12; m++) DateTime(anchor.year, m, 1)];
        lengths = [
          for (var m = 1; m <= 12; m++) DateTime(anchor.year, m + 1, 0).day,
        ];
    }

    final index = <String, int>{};
    final buckets = <PeriodBucket>[];
    for (var i = 0; i < starts.length; i++) {
      double budget = 0;
      for (var d = 0; d < lengths[i]; d++) {
        final day = DateTime(
          starts[i].year,
          starts[i].month,
          starts[i].day + d,
        );
        index[dayKey(day)] = i;
        budget += budgets.budgetOn(day);
      }
      buckets.add(
        PeriodBucket(start: starts[i], days: lengths[i], budget: budget),
      );
    }

    for (final tx in allTransactions) {
      final parsed = DateTime.tryParse(tx.date ?? '');
      if (parsed == null) continue;
      final i = index[dayKey(parsed)];
      if (i == null) continue;
      final amt = (tx.amount ?? 0).toDouble();
      final b = buckets[i];
      if (tx.datatype == 0) {
        b.income += amt;
      } else if (tx.datatype == 1) {
        b.spending += amt;
      } else if (tx.datatype == 2) {
        b.vaultSaved += amt;
      }
    }
    return buckets;
  }

  /// The vault tier ladder, lowest first.
  static const vaultTiers = [
    VaultTier(1, 'Wooden Chest'),
    VaultTier(3, 'Iron Safe'),
    VaultTier(6, 'Silver Vault'),
    VaultTier(10, 'Golden Treasury'),
    VaultTier(15, 'Diamond Vault'),
  ];

  static String vaultTierForLevel(int level) => vaultTiers
      .lastWhere((t) => level >= t.minLevel, orElse: () => vaultTiers.first)
      .name;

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
    int activeDays = 0;
    for (final entry in byDay.entries) {
      final day = DateTime.parse(entry.key);
      final b = evaluateDay(
        date: day,
        dayItems: entry.value,
        dailyBudget: budgets.budgetOn(day),
      );
      // Income-only days are not check-ins, so they don't help the grade.
      if (!b.hasActivity) continue;
      activeDays++;
      pointsEarned += b.totalPoints;
      if (b.isUnderBudget) underBudgetDays++;
    }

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
