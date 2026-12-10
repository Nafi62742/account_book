import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/core/constants/category_list.dart';
import 'package:vault_quest/features/transactions/widgets/details_widget.dart';
import 'package:vault_quest/core/utils/utils.dart';

class DetailsChart extends StatefulWidget {
  final bool embedded;

  const DetailsChart({super.key, this.embedded = false});

  @override
  State<DetailsChart> createState() => _DetailsChartState();
}

class _DetailsChartState extends State<DetailsChart>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  TrackingTimeframe _timeframe = TrackingTimeframe.monthly;
  DateTime _anchorDate = DateTime.now();

  List<Accounts> _allTransactions = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadLocalData();
    LocalDatabase.instance.dataVersion.addListener(_loadLocalData);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadLocalData);
    _tabController.dispose();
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
    });
  }

  Widget _buildAccountList(List<Accounts> items, String sym) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          AppStrings.noEntriesChart,
          style: AppTextStyles.subtitle(context),
        ),
      );
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final catIdx = (item.category ?? 0).clamp(0, category_data.length - 1);
        final color =
            AppColors.chartPalette[catIdx % AppColors.chartPalette.length];
        return AppSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          borderRadius: 12,
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(categoryIconFor(catIdx), color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category_data[catIdx],
                      style: AppTextStyles.cardTitle(context),
                    ),
                    Text(
                      item.date ?? '',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              Text(
                AppFeatures.formatMoney(item.amount ?? 0, sym),
                style: AppTextStyles.amountValue(
                  AppColors.primaryInk(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final budget = LocalDatabase.instance.dailyBudget;

    final summary = VaultGameEngine.summarizePeriod(
      allTransactions: _allTransactions,
      timeframe: _timeframe,
      anchorDate: _anchorDate,
      dailyBudget: budget,
    );

    final incomeList = <Accounts>[];
    final spendingList = <Accounts>[];
    final vaultList = <Accounts>[];
    final incomeMap = <String, double>{};
    final spendingMap = <String, double>{};
    final vaultMap = <String, double>{};

    for (final item in summary.transactions) {
      final catIdx = (item.category ?? 0).clamp(0, category_data.length - 1);
      final catName = category_data[catIdx];
      final value = (item.amount ?? 0).toDouble();
      if (item.datatype == 0) {
        incomeList.add(item);
        incomeMap[catName] = (incomeMap[catName] ?? 0) + value;
      } else if (item.datatype == 1) {
        spendingList.add(item);
        spendingMap[catName] = (spendingMap[catName] ?? 0) + value;
      } else if (item.datatype == 2) {
        vaultList.add(item);
        vaultMap[catName] = (vaultMap[catName] ?? 0) + value;
      }
    }

    final safeIncomeMap = incomeMap.isEmpty ? {'No Data': 0.0} : incomeMap;
    final safeSpendingMap =
        spendingMap.isEmpty ? {'No Data': 0.0} : spendingMap;
    final safeVaultMap = vaultMap.isEmpty ? {'No Data': 0.0} : vaultMap;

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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      });
                    },
                  ),
                  const SizedBox(height: 10),

                  // Centralized Period Navigator + Grade Badge
                  Row(
                    children: [
                      Expanded(
                        child: AppPeriodNavigator(
                          label: AppFeatures.formatPeriodLabel(
                            _anchorDate,
                            _timeframe,
                          ),
                          onPrevious: () => _shiftPeriod(-1),
                          onNext: () => _shiftPeriod(1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: gradientEffect().copyWith(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Grade ${summary.grade}',
                              style: const TextStyle(
                                color: AppColors.vaultGoldSoft,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '+${summary.pointsEarned} pts',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Tabs: Income / Spending / Vault Save
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      labelColor: AppColors.colorTextW,
                      unselectedLabelColor: AppColors.primaryInk(context),
                      indicator: buttonGradient(),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      controller: _tabController,
                      tabs: const [
                        Tab(text: AppStrings.income),
                        Tab(text: AppStrings.spending),
                        Tab(text: AppStrings.vaultSave),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 5,
              child: TabBarView(
                controller: _tabController,
                children: [
                  Center(
                    child: PieCustom(
                      context: context,
                      index: 0,
                      map: safeIncomeMap,
                      colorList: AppColors.chartPalette,
                    ),
                  ),
                  Center(
                    child: PieCustom(
                      context: context,
                      index: 1,
                      map: safeSpendingMap,
                      colorList: AppColors.chartPalette,
                    ),
                  ),
                  Center(
                    child: PieCustom(
                      context: context,
                      index: 2,
                      map: safeVaultMap,
                      colorList: AppColors.chartPalette,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAccountList(incomeList, sym),
                  _buildAccountList(spendingList, sym),
                  _buildAccountList(vaultList, sym),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
