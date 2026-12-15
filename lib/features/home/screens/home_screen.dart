import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/core/utils/utils.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/features/profile/controllers/profile_controller.dart';
import 'package:vault_quest/features/transactions/screens/search_entries_screen.dart';
import 'package:vault_quest/features/transactions/widgets/entry_tile.dart';

/// Home is about today: what's left to spend, today's quests and today's
/// entries. Past periods live in Stats, level and badges in Trophies.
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
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: SpinKitCircle(color: AppColors.colorPrime, size: 50.0),
        ),
      );
    }

    final sym = LocalDatabase.instance.currencySymbol;
    final snapshot = VaultGameEngine.buildSnapshot(
      allTransactions: _allTransactions,
      budgets: LocalDatabase.instance.budgetSchedule,
      claimedQuests: LocalDatabase.instance.claimedQuests,
    );
    final todayKey = VaultGameEngine.dayKey(DateTime.now());
    final todayEntries = _allTransactions
        .where((t) => (t.date ?? '').startsWith(todayKey))
        .toList()
        .reversed
        .toList();
    final claimed = snapshot.dailyQuests.where((q) => q.isClaimed).length;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.colorBtn,
          onRefresh: _loadData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            // Bottom room so the floating + button never covers the last row.
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 64),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.screenTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('EEEE, MMM d').format(DateTime.now()),
                          style: AppTextStyles.subtitle(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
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
                      icon: Icon(
                        Icons.search_rounded,
                        color: AppColors.activeAccent(context),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _TodayCard(today: snapshot.today, sym: sym),
              const SizedBox(height: 20),

              _SectionHeader(
                title: AppStrings.dailySavingQuests,
                trailing:
                    '$claimed/${snapshot.dailyQuests.length} '
                    '${AppStrings.claimed.toLowerCase()}',
              ),
              const SizedBox(height: 10),
              SizedBox(
                // Grows and shrinks with the text size so cards never clip
                // or leave empty space.
                height: 116 * MediaQuery.textScalerOf(context).scale(1),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: snapshot.dailyQuests.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final q = snapshot.dailyQuests[idx];
                    return _QuestCard(quest: q, onClaim: () => _claimQuest(q));
                  },
                ),
              ),
              const SizedBox(height: 20),

              _SectionHeader(
                title: AppStrings.todaysEntries,
                trailing: todayEntries.isEmpty
                    ? null
                    : '${todayEntries.length}',
              ),
              const SizedBox(height: 10),
              if (todayEntries.isEmpty)
                AppSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 26,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.savings_outlined,
                        size: 34,
                        color: AppColors.activeAccent(context)
                            .withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.noEntriesToday,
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
                for (final item in todayEntries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntryTile(
                      entry: item,
                      sym: sym,
                      showDate: false,
                      onTap: () async {
                        await openEntryDetails(context, item);
                        _loadData();
                      },
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: AppTextStyles.sectionTitle(context)),
        ),
        if (trailing != null)
          Text(trailing!, style: AppTextStyles.caption(context)),
      ],
    );
  }
}

/// Today's limit at a glance: what's left, what was spent, income, vault
/// saves and the points earned so far.
class _TodayCard extends StatelessWidget {
  final DailySavingBreakdown today;
  final String sym;

  const _TodayCard({required this.today, required this.sym});

  @override
  Widget build(BuildContext context) {
    final over = !today.isUnderBudget;
    final left = today.dailyBudget > 0
        ? (today.budgetRemaining / today.dailyBudget).clamp(0.0, 1.0)
        : 0.0;
    final headline = over
        ? AppFeatures.formatMoney(today.spending - today.dailyBudget, sym)
        : AppFeatures.formatMoney(today.budgetRemaining, sym);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
            children: [
              Expanded(
                child: Text(
                  over
                      ? AppStrings.overLimitToday
                      : AppStrings.leftToSpendToday,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '+${AppFeatures.formatNumber(today.totalPoints)} pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTextStyles.tabular,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              headline,
              style: AppTextStyles.heroAmount.copyWith(
                fontSize: 32,
                color: over ? AppColors.spendRose : Colors.white,
              ),
            ),
          ),
          Text(
            'of ${AppFeatures.formatMoney(today.dailyBudget, sym)} daily limit'
            '${today.hasActivity ? ' • ${today.tierLabel}' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: left),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  over ? AppColors.spendRose : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _TodayStat(
                label: AppStrings.spent,
                value: AppFeatures.formatMoney(today.spending, sym),
                icon: Icons.north_east_rounded,
                iconColor: AppColors.spendRose,
              ),
              _TodayStat(
                label: AppStrings.income,
                value: AppFeatures.formatMoney(today.income, sym),
                icon: Icons.south_west_rounded,
                iconColor: AppColors.incomeMint,
              ),
              _TodayStat(
                label: AppStrings.vaulted,
                value: AppFeatures.formatMoney(today.vaultDeposit, sym),
                icon: Icons.savings_rounded,
                iconColor: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _TodayStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFeatures: AppTextStyles.tabular,
              ),
            ),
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
    final accent = AppColors.activeAccent(context);
    final canClaim = quest.isCompleted && !quest.isClaimed;

    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canClaim ? accent : AppColors.borderSubtle(context),
          width: canClaim ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quest.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '+${quest.rewardPoints}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              quest.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(context),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: quest.isClaimed
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 15, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.claimed,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ],
                  )
                : GestureDetector(
                    onTap: canClaim ? onClaim : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: canClaim ? AppColors.buttonGradient : null,
                        color: canClaim ? null : accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        canClaim ? AppStrings.claimPts : AppStrings.inProgress,
                        style: TextStyle(
                          fontSize: 11.5,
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
