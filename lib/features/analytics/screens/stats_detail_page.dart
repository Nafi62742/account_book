part of 'details_chart.dart';

/// The Stats sub-pages opened from the rows under the overview card.
enum _StatsDetail { trend, breakdown, entries }

/// One Stats sub-page for the period picked on the Stats tab. It loads the
/// entries itself and refreshes when they change, so an entry edited from
/// here shows up straight away.
class _StatsDetailPage extends StatefulWidget {
  final _StatsDetail detail;
  final TrackingTimeframe timeframe;
  final DateTime anchorDate;

  const _StatsDetailPage({
    required this.detail,
    required this.timeframe,
    required this.anchorDate,
  });

  @override
  State<_StatsDetailPage> createState() => _StatsDetailPageState();
}

class _StatsDetailPageState extends State<_StatsDetailPage> {
  List<Accounts> _allTransactions = [];

  /// Entry type filter: -1 All, 0 Income, 1 Spending, 2 Vault Save.
  late int _type = widget.detail == _StatsDetail.entries ? -1 : 1;

  /// Tab order, same as Log Entry. Entries also offers "All".
  List<int> get _typeOrder => widget.detail == _StatsDetail.entries
      ? const [-1, 1, 0, 2]
      : const [1, 0, 2];

  @override
  void initState() {
    super.initState();
    _load();
    LocalDatabase.instance.dataVersion.addListener(_load);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final items = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    if (!mounted) return;
    setState(() => _allTransactions = items);
  }

  String get _title => switch (widget.detail) {
    _StatsDetail.trend => AppStrings.spendingTrend,
    _StatsDetail.breakdown => AppStrings.breakdown,
    _StatsDetail.entries => AppStrings.entries,
  };

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final budgets = LocalDatabase.instance.budgetSchedule;
    final summary = VaultGameEngine.summarizePeriod(
      allTransactions: _allTransactions,
      timeframe: widget.timeframe,
      anchorDate: widget.anchorDate,
      budgets: budgets,
    );
    final typeEntries = _type < 0
        ? summary.transactions
        : summary.transactions.where((t) => t.datatype == _type).toList();

    return AppSubPageScaffold(
      title: _title,
      subtitle: AppFeatures.formatPeriodLabel(
        widget.anchorDate,
        widget.timeframe,
      ),
      children: switch (widget.detail) {
        _StatsDetail.trend => [
          _TrendCard(
            buckets: VaultGameEngine.periodTrend(
              allTransactions: _allTransactions,
              timeframe: widget.timeframe,
              anchorDate: widget.anchorDate,
              budgets: budgets,
            ),
            timeframe: widget.timeframe,
            anchorDate: widget.anchorDate,
            sym: sym,
          ),
          const SizedBox(height: 12),
          _WithinLimitCard(summary: summary),
        ],
        _StatsDetail.breakdown => [
          _typeTabs(),
          const SizedBox(height: 12),
          _BreakdownCard(entries: typeEntries, type: _type, sym: sym),
        ],
        _StatsDetail.entries => [
          _typeTabs(),
          const SizedBox(height: 12),
          _EntriesList(entries: typeEntries, sym: sym),
        ],
      },
    );
  }

  Widget _typeTabs() {
    final order = _typeOrder;
    return AppSegmentedTabs(
      labels: [
        for (final t in order)
          switch (t) {
            -1 => AppStrings.all,
            0 => AppStrings.income,
            2 => AppStrings.vaultSave,
            _ => AppStrings.spending,
          },
      ],
      selected: order.indexOf(_type),
      onChanged: (i) => setState(() => _type = order[i]),
    );
  }
}

/// How many check-in days stayed within the daily limit.
class _WithinLimitCard extends StatelessWidget {
  final PeriodSummary summary;

  const _WithinLimitCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final checkIns = summary.activeDays;
    final accent = AppColors.activeAccent(context);
    return AppSurfaceCard(
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_rounded, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  checkIns > 0
                      ? 'Within limit on ${summary.underBudgetDays} of '
                            '$checkIns check-in '
                            '${checkIns == 1 ? 'day' : 'days'}'
                      : AppStrings.noCheckInsYet,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
            ],
          ),
          if (checkIns > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: summary.underBudgetDays / checkIns,
                minHeight: 6,
                backgroundColor: accent.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
