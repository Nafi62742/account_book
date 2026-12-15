import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_quest/core/theme/app_colors.dart';
import 'package:vault_quest/core/utils/app_features.dart';
import 'package:vault_quest/core/theme/app_text.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';

/// Reusable card surface styled consistently for both light and dark themes.
class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 14,
    this.borderColor,
    this.borderWidth = 1,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(context),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? AppColors.borderSubtle(context),
          width: borderWidth,
        ),
      ),
      // A transparent Material on top of the card colour, so ListTiles and
      // ink splashes inside the card paint above it instead of behind it.
      child: Material(type: MaterialType.transparency, child: child),
    );

    if (onTap == null) return container;
    return InkWell(
      borderRadius: BorderRadius.circular(borderRadius),
      onTap: onTap,
      child: container,
    );
  }
}

/// Reusable full-width gradient action button with glow and haptic feedback.
class AppGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final LinearGradient gradient;
  final Color shadowColor;
  final double verticalPadding;

  const AppGradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.gradient = AppColors.primaryGradient,
    this.shadowColor = AppColors.colorBtn,
    this.verticalPadding = 15,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.30),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppTextStyles.buttonLabel),
          ],
        ),
      ),
    );
  }
}

/// Reusable Royal Navy bordered `< Period >` navigator used on Home & Charts.
class AppPeriodNavigator extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const AppPeriodNavigator({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border.all(
          width: 1.7,
          color: isDark ? AppColors.colorBtn : AppColors.colorPrime,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.colorBtn,
              size: 26,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryInk(context),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.colorBtn,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable animated mode toggle pill (e.g., Spending / Vault Save / Income).
class AppModePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const AppModePill({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.surfaceCard(context),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : AppColors.primaryInk(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VaultStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color? backgroundColor;

  const VaultStatPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: AppTextStyles.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class DailySavingMeterCard extends StatelessWidget {
  final DailySavingBreakdown today;
  final String currencySymbol;
  final VoidCallback? onEditBudget;

  const DailySavingMeterCard({
    super.key,
    required this.today,
    required this.currencySymbol,
    this.onEditBudget,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = today.dailyBudget > 0
        ? (today.budgetRemaining / today.dailyBudget).clamp(0.0, 1.0)
        : 0.0;
    final barColor = !today.isUnderBudget
        ? AppColors.colorBtnError
        : ratio >= 0.5
        ? AppColors.snackBarGood
        : AppColors.vaultGold;

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                today.isUnderBudget
                    ? Icons.shield_rounded
                    : Icons.warning_amber_rounded,
                color: barColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.todaySavingMeter,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.vaultGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${today.tierLabel} • ${today.multiplier}×',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.vaultGoldDark,
                  ),
                ),
              ),
              if (onEditBudget != null) ...[
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onEditBudget,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: AppColors.subtleInk(context),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: barColor.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                today.isUnderBudget
                    ? '${AppFeatures.formatMoney(today.budgetRemaining, currencySymbol)} left of ${AppFeatures.formatMoney(today.dailyBudget, currencySymbol)}'
                    : 'Over budget by ${AppFeatures.formatMoney(today.spending - today.dailyBudget, currencySymbol)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: today.isUnderBudget
                      ? AppColors.subtleInk(context)
                      : AppColors.colorBtnError,
                  fontFeatures: AppTextStyles.tabular,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppColors.vaultGold,
                  ),
                  Text(
                    '+${today.totalPoints} pts today',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.vaultGoldDark,
                      fontFeatures: AppTextStyles.tabular,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TimeframeSegmentedControl extends StatelessWidget {
  final TrackingTimeframe selected;
  final ValueChanged<TrackingTimeframe> onChanged;

  const TimeframeSegmentedControl({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle(context)),
      ),
      child: Row(
        children: TrackingTimeframe.values.map((tf) {
          final isSelected = tf == selected;
          final label = switch (tf) {
            TrackingTimeframe.daily => AppStrings.daily,
            TrackingTimeframe.monthly => AppStrings.monthly,
            TrackingTimeframe.yearly => AppStrings.yearly,
          };
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onChanged(tf);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.buttonGradient : null,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.colorTextW
                        : AppColors.subtleInk(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
