import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/core/utils/utils.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';

/// Trophy Room: level, vault tier, streaks, records and badges.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  bool _loading = true;
  List<Accounts> _transactions = [];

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
    final txs = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    if (!mounted) return;
    setState(() {
      _transactions = txs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: SpinKitCircle(color: AppColors.colorPrime, size: 48),
        ),
      );
    }

    final sym = LocalDatabase.instance.currencySymbol;
    final snapshot = VaultGameEngine.buildSnapshot(
      allTransactions: _transactions,
      budgets: LocalDatabase.instance.budgetSchedule,
      claimedQuests: LocalDatabase.instance.claimedQuests,
    );
    final unlocked = snapshot.badges.where((b) => b.unlocked).length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.trophyRoom,
                style: AppTextStyles.screenTitle(context),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.trophyRoomSubtitle,
                style: AppTextStyles.subtitle(context),
              ),
              const SizedBox(height: 14),

              _LevelHeroCard(snapshot: snapshot),
              const SizedBox(height: 18),

              Text(
                AppStrings.vaultTiers,
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: 10),
              _TierLadder(level: snapshot.level),
              const SizedBox(height: 18),

              Text(
                AppStrings.savingsProgress,
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _SavedMiniCard(
                    label: AppStrings.today,
                    value: AppFeatures.formatMoney(snapshot.todaySaved, sym),
                  ),
                  const SizedBox(width: 10),
                  _SavedMiniCard(
                    label: AppStrings.thisMonth,
                    value: AppFeatures.formatMoney(snapshot.monthSaved, sym),
                  ),
                  const SizedBox(width: 10),
                  _SavedMiniCard(
                    label: AppStrings.thisYear,
                    value: AppFeatures.formatMoney(snapshot.yearSaved, sym),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                AppStrings.personalRecords,
                style: AppTextStyles.sectionTitle(context),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
                children: [
                  _RecordTile(
                    icon: Icons.star_rounded,
                    color: AppColors.vaultGoldDark,
                    label: AppStrings.bestDaySaved,
                    value: AppFeatures.formatMoney(
                      snapshot.bestSingleDaySaved,
                      sym,
                    ),
                  ),
                  _RecordTile(
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.colorBtnError,
                    label: AppStrings.longestStreak,
                    value: '${snapshot.bestStreak} days',
                  ),
                  _RecordTile(
                    icon: Icons.event_available_rounded,
                    color: AppColors.colorBtn,
                    label: AppStrings.daysCheckedIn,
                    value: '${snapshot.daysCheckedIn}',
                  ),
                  _RecordTile(
                    icon: Icons.savings_rounded,
                    color: AppColors.snackBarGood,
                    label: AppStrings.lifetimeVaulted,
                    value: AppFeatures.formatMoney(
                      snapshot.lifetimeVaultSaved,
                      sym,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.vaultAchievements,
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  Text(
                    '$unlocked/${snapshot.badges.length} unlocked',
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: snapshot.badges.isEmpty
                      ? 0
                      : unlocked / snapshot.badges.length,
                  minHeight: 6,
                  backgroundColor: AppColors.colorPrime.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.vaultGold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...snapshot.badges.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _BadgeTile(badge: b),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelHeroCard extends StatelessWidget {
  final VaultGameSnapshot snapshot;

  const _LevelHeroCard({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final toNext = snapshot.pointsPerLevel - snapshot.pointsInCurrentLevel;
    final bonusPct = ((snapshot.streakMultiplier - 1) * 100).round();

    return Container(
      width: double.infinity,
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
        children: [
          Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: snapshot.levelProgress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.vaultGoldBright,
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'LEVEL',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            '${snapshot.level}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _tierIcon(snapshot.vaultTierName),
                          size: 18,
                          color: AppColors.vaultGoldSoft,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            snapshot.vaultTierName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.vaultGoldSoft,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppFeatures.formatNumber(snapshot.totalPoints)} pts',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        fontFeatures: AppTextStyles.tabular,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$toNext pts to Level ${snapshot.level + 1}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _HeroPillStat(
                icon: Icons.local_fire_department_rounded,
                label: 'Streak',
                value: '${snapshot.currentStreak}d',
              ),
              _HeroPillStat(
                icon: Icons.emoji_events_rounded,
                label: 'Best',
                value: '${snapshot.bestStreak}d',
              ),
              _HeroPillStat(
                icon: Icons.shield_rounded,
                label: 'Shields',
                value: '${snapshot.streakShields}',
              ),
            ],
          ),
          if (bonusPct > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Streak bonus: +$bonusPct% on today\'s points',
              style: const TextStyle(
                color: AppColors.vaultGoldSoft,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

IconData _tierIcon(String tierName) => switch (tierName) {
  'Iron Safe' => Icons.lock_rounded,
  'Silver Vault' => Icons.shield_rounded,
  'Golden Treasury' => Icons.account_balance_rounded,
  'Diamond Vault' => Icons.diamond_rounded,
  _ => Icons.inventory_2_rounded,
};

class _TierLadder extends StatelessWidget {
  final int level;

  const _TierLadder({required this.level});

  @override
  Widget build(BuildContext context) {
    const tiers = VaultGameEngine.vaultTiers;
    final current = VaultGameEngine.vaultTierForLevel(level);

    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final tier in tiers)
            Expanded(
              child: _TierStep(
                tier: tier,
                reached: level >= tier.minLevel,
                isCurrent: tier.name == current,
              ),
            ),
        ],
      ),
    );
  }
}

class _TierStep extends StatelessWidget {
  final VaultTier tier;
  final bool reached;
  final bool isCurrent;

  const _TierStep({
    required this.tier,
    required this.reached,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.subtleInk(context);
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: reached ? AppColors.goldGradient : null,
            color: reached
                ? null
                : AppColors.colorPrime.withValues(alpha: 0.08),
            border: isCurrent
                ? Border.all(color: AppColors.colorBtn, width: 2.5)
                : null,
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppColors.vaultGold.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            reached ? _tierIcon(tier.name) : Icons.lock_outline_rounded,
            size: 20,
            color: reached ? Colors.white : muted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tier.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.15,
            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
            color: reached ? AppColors.primaryInk(context) : muted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Lv.${tier.minLevel}+',
          style: TextStyle(fontSize: 10, color: muted),
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final VaultBadge badge;

  const _BadgeTile({required this.badge});

  static IconData _iconFor(String id) => switch (id) {
    'first_log' => Icons.edit_note_rounded,
    'first_vault' => Icons.savings_rounded,
    'daily_saver' => Icons.star_rounded,
    'streak_3' => Icons.local_fire_department_rounded,
    'streak_7' => Icons.whatshot_rounded,
    'pts_1000' => Icons.military_tech_rounded,
    'pts_5000' => Icons.workspace_premium_rounded,
    'month_10k' => Icons.emoji_events_rounded,
    _ => Icons.workspace_premium_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.subtleInk(context);
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      borderColor: badge.unlocked
          ? AppColors.vaultGold.withValues(alpha: 0.55)
          : null,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: badge.unlocked ? AppColors.goldGradient : null,
              color: badge.unlocked
                  ? null
                  : AppColors.colorPrime.withValues(alpha: 0.08),
            ),
            child: Icon(
              _iconFor(badge.id),
              size: 21,
              color: badge.unlocked ? Colors.white : muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        badge.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: badge.unlocked
                              ? AppColors.primaryInk(context)
                              : muted,
                        ),
                      ),
                    ),
                    if (badge.unlocked)
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: AppColors.snackBarGood,
                      )
                    else if (badge.progressText.isNotEmpty)
                      Text(
                        badge.progressText,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: muted,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  badge.description,
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                if (!badge.unlocked) ...[
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: badge.progress,
                      minHeight: 5,
                      backgroundColor: AppColors.colorPrime.withValues(
                        alpha: 0.08,
                      ),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.colorBtn,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _RecordTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryInk(context),
                    fontFeatures: AppTextStyles.tabular,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPillStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeroPillStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.vaultGoldSoft),
          const SizedBox(width: 5),
          Text(
            '$value $label',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedMiniCard extends StatelessWidget {
  final String label;
  final String value;

  const _SavedMiniCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Text(label, style: AppTextStyles.caption(context)),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.amountValue(
                AppColors.snackBarGood,
                size: 14.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
