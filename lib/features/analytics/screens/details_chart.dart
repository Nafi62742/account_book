import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/core/utils/utils.dart';

/// Treasury Analytics: period overview, spending trend against the daily
/// limit, category breakdown and the period's entries.
class DetailsChart extends StatefulWidget {
  final bool embedded;

  const DetailsChart({super.key, this.embedded = false});

  @override
  State<DetailsChart> createState() => _DetailsChartState();
}

class _DetailsChartState extends State<DetailsChart> {
  TrackingTimeframe _timeframe = TrackingTimeframe.monthly;
  DateTime _anchorDate = DateTime.now();

  /// Entry type shown in the breakdown: 0 Income, 1 Spending, 2 Vault Save.
  int _type = 1;
  bool _showAllEntries = false;

  List<Accounts> _allTransactions = [];

  static const _entryPreviewCount = 6;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
    LocalDatabase.instance.dataVersion.addListener(_loadLocalData);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadLocalData);
    super.dispose();
  }

  Future<void> _loadLocalData() async {
    final items = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    if (!mounted) return;
    setState(() {
      _allTransactions = items;
    });
  }

  void _shiftPeriod(int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      _anchorDate = AppFeatures.shiftPeriod(_anchorDate, _timeframe, delta);
      _showAllEntries = false;
    });
  }

  void _selectType(int type) {
    if (type == _type) return;
    HapticFeedback.selectionClick();
    setState(() {
      _type = type;
      _showAllEntries = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final budgets = LocalDatabase.instance.budgetSchedule;

    final summary = VaultGameEngine.summarizePeriod(
      allTransactions: _allTransactions,
      timeframe: _timeframe,
      anchorDate: _anchorDate,
      budgets: budgets,
    );
    final previous = VaultGameEngine.summarizePeriod(
      allTransactions: _allTransactions,
      timeframe: _timeframe,
      anchorDate: AppFeatures.shiftPeriod(_anchorDate, _timeframe, -1),
      budgets: budgets,
    );
    final trend = VaultGameEngine.periodTrend(
      allTransactions: _allTransactions,
      timeframe: _timeframe,
      anchorDate: _anchorDate,
      budgets: budgets,
    );
    final typeEntries = summary.transactions
        .where((t) => t.datatype == _type)
        .toList();

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              title: Text(
                AppStrings.treasuryAnalytics,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryInk(context),
                ),
              ),
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: AppColors.primaryInk(context),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              centerTitle: true,
            ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            if (widget.embedded) ...[
              Text(
                AppStrings.treasuryAnalytics,
                style: AppTextStyles.screenTitle(context),
              ),
              const SizedBox(height: 10),
            ],
            TimeframeSegmentedControl(
              selected: _timeframe,
              onChanged: (tf) {
                setState(() {
                  _timeframe = tf;
                  _anchorDate = DateTime.now();
                  _showAllEntries = false;
                });
              },
            ),
            const SizedBox(height: 10),
            AppPeriodNavigator(
              label: AppFeatures.formatPeriodLabel(_anchorDate, _timeframe),
              onPrevious: () => _shiftPeriod(-1),
              onNext: () => _shiftPeriod(1),
            ),
            const SizedBox(height: 14),

            _OverviewCard(
              summary: summary,
              previous: previous,
              timeframe: _timeframe,
              sym: sym,
            ),
            const SizedBox(height: 14),

            _TrendCard(
              buckets: trend,
              timeframe: _timeframe,
              anchorDate: _anchorDate,
              sym: sym,
            ),
            const SizedBox(height: 14),

            _TypeSelector(selected: _type, onChanged: _selectType),
            const SizedBox(height: 10),
            _BreakdownCard(entries: typeEntries, type: _type, sym: sym),
            const SizedBox(height: 14),

            _EntriesCard(
              entries: typeEntries,
              sym: sym,
              showAll: _showAllEntries,
              previewCount: _entryPreviewCount,
              onToggle: () =>
                  setState(() => _showAllEntries = !_showAllEntries),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Overview

class _OverviewCard extends StatelessWidget {
  final PeriodSummary summary;
  final PeriodSummary previous;
  final TrackingTimeframe timeframe;
  final String sym;

  const _OverviewCard({
    required this.summary,
    required this.previous,
    required this.timeframe,
    required this.sym,
  });

  String get _previousName => switch (timeframe) {
    TrackingTimeframe.daily => 'yesterday',
    TrackingTimeframe.monthly => 'last month',
    TrackingTimeframe.yearly => 'last year',
  };

  @override
  Widget build(BuildContext context) {
    final net = summary.netBalance;
    final netText =
        '${net < 0 ? '−' : '+'}${AppFeatures.formatMoney(net.abs(), sym)}';
    final checkIns = summary.activeDays;
    final hasGrade = summary.grade != VaultGameEngine.noGrade;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: gradientEffect().copyWith(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.colorPrime.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.netBalance,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        netText,
                        style: TextStyle(
                          color: net < 0
                              ? AppColors.spendRose
                              : AppColors.incomeMint,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Income minus spending',
                      style: TextStyle(color: Colors.white60, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              _GradeBadge(
                grade: summary.grade,
                points: summary.pointsEarned,
                active: hasGrade,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _FlowStat(
                label: AppStrings.income,
                icon: Icons.south_west_rounded,
                color: AppColors.incomeMint,
                value: summary.income,
                previous: previous.income,
                sym: sym,
              ),
              _FlowStat(
                label: AppStrings.spending,
                icon: Icons.north_east_rounded,
                color: AppColors.spendRose,
                value: summary.spending,
                previous: previous.spending,
                sym: sym,
              ),
              _FlowStat(
                label: 'Vaulted',
                icon: Icons.savings_rounded,
                color: AppColors.vaultGoldSoft,
                value: summary.vaultSaved,
                previous: previous.vaultSaved,
                sym: sym,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Changes compare with $_previousName',
            style: const TextStyle(color: Colors.white54, fontSize: 10.5),
          ),
          if (checkIns > 0) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.shield_rounded,
                  size: 15,
                  color: AppColors.vaultGoldSoft,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Within limit on ${summary.underBudgetDays} of '
                    '$checkIns check-in ${checkIns == 1 ? 'day' : 'days'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: summary.underBudgetDays / checkIns,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.vaultGoldBright,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GradeBadge extends StatelessWidget {
  final String grade;
  final int points;
  final bool active;

  const _GradeBadge({
    required this.grade,
    required this.points,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: active ? AppColors.goldGradient : null,
            color: active ? null : Colors.white.withValues(alpha: 0.14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 2,
            ),
          ),
          child: Text(
            grade,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'GRADE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          '+${AppFeatures.formatNumber(points)} pts',
          style: const TextStyle(
            color: AppColors.vaultGoldSoft,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _FlowStat extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final double value;
  final double previous;
  final String sym;

  const _FlowStat({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.previous,
    required this.sym,
  });

  /// Percent change vs. the previous period; null when it can't be computed.
  int? get _pct =>
      previous <= 0 ? null : ((value - previous) / previous * 100).round();

  String get _change {
    final pct = _pct;
    if (pct == null) return value > 0 ? 'New' : '–';
    if (pct == 0) return '±0%';
    return '${pct.abs()}%';
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                AppFeatures.formatMoney(value, sym),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                if ((_pct ?? 0) != 0)
                  Icon(
                    _pct! > 0
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 11,
                    color: color,
                  ),
                Text(
                  _change,
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trend

class _TrendCard extends StatelessWidget {
  final List<PeriodBucket> buckets;
  final TrackingTimeframe timeframe;
  final DateTime anchorDate;
  final String sym;

  const _TrendCard({
    required this.buckets,
    required this.timeframe,
    required this.anchorDate,
    required this.sym,
  });

  static const _chartHeight = 130.0;

  /// Buckets that have started (no future days or months).
  List<PeriodBucket> _elapsed(DateTime today) =>
      buckets.where((b) => !b.start.isAfter(today)).toList();

  String _average(DateTime today) {
    final elapsed = _elapsed(today);
    if (elapsed.isEmpty) return '';
    final total = elapsed.fold<double>(0, (s, b) => s + b.spending);
    final avg = total / elapsed.length;
    final unit = timeframe == TrackingTimeframe.yearly ? 'month' : 'day';
    final prefix = timeframe == TrackingTimeframe.daily ? '7-day avg ' : 'Avg ';
    return '$prefix${AppFeatures.formatMoney(avg, sym)}/$unit';
  }

  String _label(PeriodBucket b, int i) {
    switch (timeframe) {
      case TrackingTimeframe.daily:
        return DateFormat('E').format(b.start).substring(0, 1);
      case TrackingTimeframe.monthly:
        final d = b.start.day;
        return (d == 1 || d % 5 == 0) ? '$d' : '';
      case TrackingTimeframe.yearly:
        return DateFormat('MMM').format(b.start).substring(0, 1);
    }
  }

  String _tooltip(PeriodBucket b) {
    final when = timeframe == TrackingTimeframe.yearly
        ? DateFormat('MMMM').format(b.start)
        : DateFormat('EEE, MMM d').format(b.start);
    return '$when\nSpent ${AppFeatures.formatMoney(b.spending, sym)} '
        'of ${AppFeatures.formatMoney(b.budget, sym)}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final maxValue = buckets.fold<double>(
      1,
      (m, b) => max(m, max(b.spending, b.budget)),
    );
    final thin = buckets.length > 14;
    final over = _elapsed(today).where((b) => b.overBudget).length;

    return AppSurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.spendingTrend,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              Text(_average(today), style: AppTextStyles.caption(context)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: _chartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final b in buckets)
                  Expanded(
                    child: _TrendBar(
                      bucket: b,
                      maxValue: maxValue,
                      height: _chartHeight,
                      future: b.start.isAfter(today),
                      thin: thin,
                      tooltip: _tooltip(b),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (var i = 0; i < buckets.length; i++)
                Expanded(
                  child: Text(
                    _label(buckets[i], i),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.subtleInk(context),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _LegendDot(
                color: AppColors.colorBtn,
                label: AppStrings.withinLimit,
              ),
              _LegendDot(
                color: AppColors.colorBtnError,
                label: over > 0
                    ? '${AppStrings.overLimit} ($over)'
                    : AppStrings.overLimit,
              ),
              const _LegendDot(
                color: AppColors.vaultGold,
                label: AppStrings.dailyLimit,
                line: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  final PeriodBucket bucket;
  final double maxValue;
  final double height;
  final bool future;
  final bool thin;
  final String tooltip;

  const _TrendBar({
    required this.bucket,
    required this.maxValue,
    required this.height,
    required this.future,
    required this.thin,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final barHeight = height * (bucket.spending / maxValue);
    final limitBottom = height * (bucket.budget / maxValue);
    final color = bucket.overBudget
        ? AppColors.colorBtnError
        : AppColors.colorBtn;

    return Tooltip(
      message: tooltip,
      triggerMode: TooltipTriggerMode.tap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: thin ? 1 : 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Track
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.colorPrime.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(thin ? 2 : 6),
                ),
              ),
            ),
            if (bucket.spending > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: max(3, barHeight),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(thin ? 2 : 6),
                    ),
                  ),
                ),
              ),
            if (bucket.budget > 0)
              Positioned(
                left: thin ? -1 : -2,
                right: thin ? -1 : -2,
                bottom: limitBottom - 1,
                height: 2,
                child: ColoredBox(
                  color: AppColors.vaultGold.withValues(
                    alpha: future ? 0.35 : 0.9,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool line;

  const _LegendDot({
    required this.color,
    required this.label,
    this.line = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: line ? 14 : 9,
          height: line ? 2.5 : 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(line ? 1 : 3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTextStyles.caption(context)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Breakdown

class _TypeSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _TypeSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = [
      AppStrings.income,
      AppStrings.spending,
      AppStrings.vaultSave,
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle(context)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    gradient: selected == i ? AppColors.buttonGradient : null,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected == i
                          ? AppColors.colorTextW
                          : AppColors.primaryInk(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryTotal {
  final int index;
  final String name;
  final IconData icon;
  final Color color;
  double amount = 0;
  int count = 0;

  _CategoryTotal(this.index, this.name, this.icon, this.color);
}

class _BreakdownCard extends StatelessWidget {
  final List<Accounts> entries;
  final int type;
  final String sym;

  const _BreakdownCard({
    required this.entries,
    required this.type,
    required this.sym,
  });

  @override
  Widget build(BuildContext context) {
    final totals = <int, _CategoryTotal>{};
    for (final e in entries) {
      final idx = clampCategory(type, e.category);
      final t = totals.putIfAbsent(
        idx,
        () => _CategoryTotal(
          idx,
          categoryNameFor(type, idx),
          categoryIconFor(type, idx),
          AppColors.chartPalette[idx % AppColors.chartPalette.length],
        ),
      );
      t.amount += (e.amount ?? 0).toDouble();
      t.count++;
    }
    final ranked = totals.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final total = ranked.fold<double>(0, (s, t) => s + t.amount);

    if (ranked.isEmpty || total <= 0) {
      return AppSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        borderRadius: 16,
        child: Column(
          children: [
            Icon(
              Icons.donut_large_rounded,
              size: 34,
              color: AppColors.subtleInk(context),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.noEntriesChart,
              style: AppTextStyles.subtitle(context),
            ),
          ],
        ),
      );
    }

    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.breakdown, style: AppTextStyles.cardTitle(context)),
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    dataMap: {for (final t in ranked) t.name: t.amount},
                    colorList: [for (final t in ranked) t.color],
                    chartType: ChartType.ring,
                    ringStrokeWidth: 22,
                    chartRadius: 170,
                    animationDuration: const Duration(milliseconds: 600),
                    legendOptions: const LegendOptions(showLegends: false),
                    chartValuesOptions: const ChartValuesOptions(
                      showChartValues: false,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        typeData[type],
                        style: AppTextStyles.caption(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFeatures.formatMoney(total, sym),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryInk(context),
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                      Text(
                        '${entries.length} '
                        '${entries.length == 1 ? 'entry' : 'entries'}',
                        style: AppTextStyles.caption(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final t in ranked)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CategoryRow(total: t, share: t.amount / total, sym: sym),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final _CategoryTotal total;
  final double share;
  final String sym;

  const _CategoryRow({
    required this.total,
    required this.share,
    required this.sym,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: total.color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(total.icon, size: 18, color: total.color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      total.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle(context),
                    ),
                  ),
                  Text(
                    AppFeatures.formatMoney(total.amount, sym),
                    style: AppTextStyles.amountValue(
                      AppColors.primaryInk(context),
                      size: 13.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 5,
                        backgroundColor: total.color.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(total.color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${(share * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Entries

class _EntriesCard extends StatelessWidget {
  final List<Accounts> entries;
  final String sym;
  final bool showAll;
  final int previewCount;
  final VoidCallback onToggle;

  const _EntriesCard({
    required this.entries,
    required this.sym,
    required this.showAll,
    required this.previewCount,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final shown = showAll ? entries : entries.take(previewCount).toList();

    return AppSurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.entries,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              Text('${entries.length}', style: AppTextStyles.caption(context)),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: AppColors.borderSubtle(context)),
            _EntryRow(entry: shown[i], sym: sym),
          ],
          if (entries.length > previewCount)
            Center(
              child: TextButton(
                onPressed: onToggle,
                child: Text(
                  showAll ? AppStrings.showLess : 'Show all ${entries.length}',
                  style: const TextStyle(
                    color: AppColors.colorBtn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  final Accounts entry;
  final String sym;

  const _EntryRow({required this.entry, required this.sym});

  @override
  Widget build(BuildContext context) {
    final idx = clampCategory(entry.datatype, entry.category);
    final color = AppColors.chartPalette[idx % AppColors.chartPalette.length];
    final parsed = DateTime.tryParse(entry.date ?? '');
    final dateText = parsed == null
        ? (entry.date ?? '')
        : DateFormat('EEE, MMM d').format(parsed);
    final memo = (entry.memo ?? '').trim();
    final sign = entry.datatype == 0 ? '+' : (entry.datatype == 1 ? '−' : '');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(categoryIconFor(entry.datatype, idx), size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memo.isEmpty ? categoryNameFor(entry.datatype, idx) : memo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle(context),
                ),
                Text(
                  memo.isEmpty
                      ? dateText
                      : '${categoryNameFor(entry.datatype, idx)} • $dateText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Text(
            '$sign${AppFeatures.formatMoney(entry.amount ?? 0, sym)}',
            style: AppTextStyles.amountValue(
              AppColors.typeColor(entry.datatype),
              size: 14,
            ),
          ),
        ],
      ),
    );
  }
}
