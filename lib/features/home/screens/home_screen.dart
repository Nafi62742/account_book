import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:vault_quest/features/transactions/screens/search_entries_screen.dart';
import 'package:vault_quest/features/profile/controllers/profile_controller.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/core/utils/utils.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProfileController controller = Get.put(ProfileController());

  bool _loading = true;
  String _userName = AppStrings.defaultUserName;
  List<Accounts> _allTransactions = [];
  TrackingTimeframe _timeframe = TrackingTimeframe.daily;
  DateTime _anchorDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
    LocalDatabase.instance.dataVersion.addListener(_loadData);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadData);
    super.dispose();
  }

  Future<void> _loadData() async {
    final items = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    final UserModel? user = await controller.getuserData();

    if (!mounted) return;
    setState(() {
      _allTransactions = items;
      _userName = (user?.fullName?.trim().isNotEmpty ?? false)
          ? user!.fullName!
          : AppStrings.defaultUserName;
      _loading = false;
    });
  }

  void _shiftPeriod(int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      _anchorDate = AppFeatures.shiftPeriod(_anchorDate, _timeframe, delta);
    });
  }

  Future<void> _claimQuest(DailyQuest quest) async {
    if (!quest.isCompleted || quest.isClaimed) return;
    final ok = await LocalDatabase.instance.claimQuest(quest.claimKey);
    if (ok && mounted) {
      HapticFeedback.heavyImpact();
      AppFeatures.showSnackBar(
        context,
        'Quest Complete! +${quest.rewardPoints} Vault Points claimed!',
        backgroundColor: AppColors.snackBarGood,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;

    final snapshot = VaultGameEngine.buildSnapshot(
      allTransactions: _allTransactions,
      budgets: LocalDatabase.instance.budgetSchedule,
      claimedQuests: LocalDatabase.instance.claimedQuests,
    );

    final period = VaultGameEngine.summarizePeriod(
      allTransactions: _allTransactions,
      timeframe: _timeframe,
      anchorDate: _anchorDate,
      budgets: LocalDatabase.instance.budgetSchedule,
    );

    final periodTitle = switch (_timeframe) {
      TrackingTimeframe.daily => AppStrings.dailyBalance,
      TrackingTimeframe.monthly => AppStrings.monthlyBalance,
      TrackingTimeframe.yearly => AppStrings.yearlyBalance,
    };

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(
                child: SpinKitCircle(color: AppColors.colorPrime, size: 50.0),
              )
            : RefreshIndicator(
                color: AppColors.colorBtn,
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Greeting + Level/Streak Pills + Chart Button
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _userName,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryInk(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    VaultStatPill(
                                      icon: Icons.workspace_premium_rounded,
                                      label:
                                          'Lv.${snapshot.level} ${snapshot.vaultTierName}',
                                      color: AppColors.activeAccent(context),
                                    ),
                                    VaultStatPill(
                                      icon: Icons.local_fire_department_rounded,
                                      label: '${snapshot.currentStreak}d',
                                      color: AppColors.vaultGoldDark,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.borderSubtle(context),
                              ),
                            ),
                            child: IconButton(
                              tooltip: AppStrings.searchEntries,
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SearchEntriesScreen(),
                                ),
                              ),
                              icon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.colorBtn,
                                size: 26,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Daily / Monthly / Yearly Switcher
                      TimeframeSegmentedControl(
                        selected: _timeframe,
                        onChanged: (tf) {
                          setState(() {
                            _timeframe = tf;
                            _anchorDate = DateTime.now();
                          });
                        },
                      ),
                      const SizedBox(height: 14),

                      // Signature Royal Blue Gradient Hero Card + XP Progress Bar
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                        decoration: gradientEffect().copyWith(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.colorPrime.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  periodTitle,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.bolt_rounded,
                                        color: AppColors.vaultGoldBright,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${AppFeatures.formatNumber(snapshot.totalPoints)} pts',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: AppTextStyles.tabular,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: period.netBalance),
                              duration: const Duration(milliseconds: 450),
                              builder: (context, value, _) {
                                return Text(
                                  AppFeatures.formatMoney(value, sym),
                                  style: AppTextStyles.heroAmount,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _HeroMetric(
                                  label: AppStrings.income,
                                  value: AppFeatures.formatMoney(
                                    period.income,
                                    sym,
                                  ),
                                  icon: Icons.arrow_downward_rounded,
                                  iconColor: AppColors.incomeMint,
                                ),
                                _HeroMetric(
                                  label: AppStrings.spending,
                                  value: AppFeatures.formatMoney(
                                    period.spending,
                                    sym,
                                  ),
                                  icon: Icons.arrow_upward_rounded,
                                  iconColor: AppColors.spendRose,
                                ),
                                _HeroMetric(
                                  label: AppStrings.vaultSaved,
                                  value: AppFeatures.formatMoney(
                                    period.vaultSaved,
                                    sym,
                                  ),
                                  icon: Icons.savings_rounded,
                                  iconColor: AppColors.vaultGoldSoft,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Next Level (${snapshot.pointsInCurrentLevel}/${snapshot.pointsPerLevel} pts)',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '+${period.pointsEarned} pts this period',
                                  style: const TextStyle(
                                    color: AppColors.vaultGoldSoft,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: snapshot.levelProgress,
                                minHeight: 6,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.2,
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.vaultGoldBright,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Today's Saving & Points Meter Card
                      DailySavingMeterCard(
                        today: snapshot.today,
                        currencySymbol: sym,
                        onEditBudget: () =>
                            AppFeatures.showEditDailyBudgetDialog(context),
                      ),
                      const SizedBox(height: 16),

                      // Daily Quests Strip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.dailySavingQuests,
                            style: AppTextStyles.sectionTitle(context),
                          ),
                          Text(
                            '${snapshot.dailyQuests.where((q) => q.isClaimed).length}/${snapshot.dailyQuests.length} ${AppStrings.claimed.toLowerCase()}',
                            style: AppTextStyles.caption(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 98,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: snapshot.dailyQuests.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, idx) {
                            final q = snapshot.dailyQuests[idx];
                            return _QuestCard(
                              quest: q,
                              onClaim: () => _claimQuest(q),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Centralized Outlined Period Switcher
                      AppPeriodNavigator(
                        label: AppFeatures.formatPeriodLabel(
                          _anchorDate,
                          _timeframe,
                          highlightToday: true,
                        ),
                        onPrevious: () => _shiftPeriod(-1),
                        onNext: () => _shiftPeriod(1),
                      ),
                      const SizedBox(height: 14),

                      // Transaction List for Active Period
                      if (period.transactions.isEmpty)
                        AppSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            vertical: 28,
                            horizontal: 16,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.savings_outlined,
                                size: 36,
                                color: AppColors.colorBtn.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppStrings.noEntriesPeriod,
                                style: AppTextStyles.cardTitle(context),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppStrings.noEntriesHint,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.subtitle(context),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: period.transactions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = period.transactions[index];
                            final catIdx = clampCategory(
                              item.datatype,
                              item.category,
                            );
                            final dateStr = (item.date ?? '').length >= 10
                                ? item.date!.substring(0, 10)
                                : (item.date ?? '');
                            // Same per-category colour as Treasury Analytics.
                            final catColor =
                                AppColors.chartPalette[catIdx %
                                    AppColors.chartPalette.length];
                            final typeColor = AppColors.typeColor(
                              item.datatype,
                            );
                            final prefix =
                                (item.datatype == 0 || item.datatype == 2)
                                ? '+'
                                : '-';

                            return AppSurfaceCard(
                              padding: const EdgeInsets.all(12),
                              onTap: () async {
                                await openEntryDetails(
                                  context,
                                  item,
                                  index: index,
                                );
                                _loadData();
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: catColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      categoryIconFor(item.datatype, catIdx),
                                      color: catColor,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          categoryNameFor(
                                            item.datatype,
                                            catIdx,
                                          ),
                                          style: AppTextStyles.cardTitle(
                                            context,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          (item.memo?.trim().isNotEmpty ??
                                                  false)
                                              ? '${item.memo} • $dateStr'
                                              : dateStr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption(context),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$prefix${AppFeatures.formatMoney(item.amount ?? 0, sym)}',
                                        style: AppTextStyles.amountValue(
                                          typeColor,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        typeData[(item.datatype ?? 1).clamp(
                                          0,
                                          typeData.length - 1,
                                        )],
                                        style: AppTextStyles.caption(context),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 3),
              Text(label, style: AppTextStyles.heroMetricLabel),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.heroMetricValue,
          ),
        ],
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  final DailyQuest quest;
  final VoidCallback onClaim;

  const _QuestCard({required this.quest, required this.onClaim});

  @override
  Widget build(BuildContext context) {
    final canClaim = quest.isCompleted && !quest.isClaimed;
    return Container(
      width: 195,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canClaim
              ? AppColors.vaultGold
              : quest.isClaimed
              ? AppColors.vaultGold.withValues(alpha: 0.55)
              : AppColors.borderSubtle(context),
          width: canClaim ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quest.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryInk(context),
                  ),
                ),
              ),
              Text(
                '+${quest.rewardPoints}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.vaultGoldDark,
                ),
              ),
            ],
          ),
          Text(
            quest.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: AppColors.subtleInk(context)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: quest.isClaimed
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: AppColors.snackBarGood,
                      ),
                      SizedBox(width: 4),
                      Text(
                        AppStrings.claimed,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.snackBarGood,
                        ),
                      ),
                    ],
                  )
                : GestureDetector(
                    onTap: canClaim ? onClaim : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: canClaim ? AppColors.goldGradient : null,
                        color: canClaim
                            ? null
                            : AppColors.colorPrime.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        canClaim ? AppStrings.claimPts : AppStrings.inProgress,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: canClaim
                              ? Colors.white
                              : AppColors.subtleInk(context),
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
