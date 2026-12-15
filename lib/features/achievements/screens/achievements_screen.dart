import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/core/utils/utils.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';

/// Trophy Room: level, vault tier, streak, records and badges.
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
    final accent = AppColors.activeAccent(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          // Bottom room so the floating + button never covers the last badge.
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 64),
          children: [
            Text(
              AppStrings.trophyRoom,
              style: AppTextStyles.screenTitle(context),
            ),
            const SizedBox(height: 14),

            _LevelHeroCard(snapshot: snapshot),
            const SizedBox(height: 20),

            Text(
              AppStrings.vaultTiers,
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 10),
            _TierLadder(level: snapshot.level),
            const SizedBox(height: 20),

            Text(
              AppStrings.personalRecords,
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 10),
            _TwoColumn(
              children: [
                _RecordTile(
                  icon: Icons.star_rounded,
                  label: AppStrings.bestDaySaved,
                  value: AppFeatures.formatMoney(
                    snapshot.bestSingleDaySaved,
                    sym,
                  ),
                ),
                _RecordTile(
                  icon: Icons.local_fire_department_rounded,
                  label: AppStrings.longestStreak,
                  value:
                      '${snapshot.bestStreak} '
                      '${snapshot.bestStreak == 1 ? 'day' : 'days'}',
                ),
                _RecordTile(
                  icon: Icons.event_available_rounded,
                  label: AppStrings.daysCheckedIn,
                  value: '${snapshot.daysCheckedIn}',
                ),
                _RecordTile(
                  icon: Icons.savings_rounded,
                  label: AppStrings.lifetimeVaulted,
                  value: AppFeatures.formatMoney(
                    snapshot.lifetimeVaultSaved,
                    sym,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.vaultAchievements,
                    style: AppTextStyles.sectionTitle(context),
                  ),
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
                backgroundColor: accent.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 12),
            for (final b in snapshot.badges)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BadgeTile(badge: b),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lays children out two per row; tiles in a row share the taller height.
class _TwoColumn extends StatelessWidget {
  final List<Widget> children;

  const _TwoColumn({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: children[i]),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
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
                width: 80,
                height: 80,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: snapshot.levelProgress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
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
                              fontSize: 24,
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
                          size: 17,
                          color: AppColors.vaultGoldSoft,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            snapshot.vaultTierName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.vaultGoldSoft,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${AppFeatures.formatNumber(snapshot.totalPoints)} pts',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                    ),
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
            children: [
              Expanded(
                child: _HeroPillStat(
                  icon: Icons.local_fire_department_rounded,
                  text:
                      '${snapshot.currentStreak}-day streak'
                      '${bonusPct > 0 ? ' • +$bonusPct%' : ''}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroPillStat(
                  icon: Icons.shield_rounded,
                  text:
                      '${snapshot.streakShields} '
                      '${snapshot.streakShields == 1 ? 'shield' : 'shields'}',
                ),
              ),
            ],
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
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
    final accent = AppColors.activeAccent(context);
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: reached ? AppColors.primaryGradient : null,
            color: reached ? null : accent.withValues(alpha: 0.08),
            border: isCurrent
                ? Border.all(color: accent.withValues(alpha: 0.35), width: 3)
                : null,
          ),
          child: Icon(
            reached ? _tierIcon(tier.name) : Icons.lock_outline_rounded,
            size: 19,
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
    final accent = AppColors.activeAccent(context);
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      borderColor: badge.unlocked ? accent.withValues(alpha: 0.4) : null,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: badge.unlocked ? AppColors.primaryGradient : null,
              color: badge.unlocked ? null : accent.withValues(alpha: 0.08),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: badge.unlocked
                              ? AppColors.primaryInk(context)
                              : muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (badge.unlocked)
                      Icon(Icons.check_circle_rounded, size: 18, color: accent)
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
                      backgroundColor: accent.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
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
  final String label;
  final String value;

  const _RecordTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.activeAccent(context);
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryInk(context),
                fontFeatures: AppTextStyles.tabular,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, maxLines: 2, style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}

class _HeroPillStat extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroPillStat({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: AppColors.vaultGoldSoft),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
