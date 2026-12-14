import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/features/transactions/screens/add_transaction_screen.dart';
import 'package:vault_quest/features/analytics/screens/details_chart.dart';
import 'package:vault_quest/features/home/screens/home_screen.dart';
import 'package:vault_quest/features/profile/screens/my_profile.dart';

class Footer extends StatefulWidget {
  const Footer({super.key});

  @override
  State<Footer> createState() => _FooterState();
}

class _FooterState extends State<Footer> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.lightImpact();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final inactiveColor = AppColors.navInactive(context);

    final pages = <Widget>[
      HomePage(onOpenCharts: () => _selectTab(1)),
      const DetailsChart(embedded: true),
      AddTransactionScreen(onTransactionSaved: () => _selectTab(0)),
      const MyProfile(),
    ];

    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.navBarBackground(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderSubtle(context)),
            boxShadow: [
              BoxShadow(
                color: AppColors.colorPrime.withValues(
                  alpha: isDark ? 0.35 : 0.12,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.dashboard_rounded,
                label: AppStrings.navHome,
                selected: _currentIndex == 0,
                inactiveColor: inactiveColor,
                onTap: () => _selectTab(0),
              ),
              _NavItem(
                icon: Icons.pie_chart_rounded,
                label: AppStrings.navStats,
                selected: _currentIndex == 1,
                inactiveColor: inactiveColor,
                onTap: () => _selectTab(1),
              ),
              _CenterAddButton(
                selected: _currentIndex == 2,
                onTap: () => _selectTab(2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: AppStrings.navProfile,
                selected: _currentIndex == 3,
                inactiveColor: inactiveColor,
                onTap: () => _selectTab(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.activeAccent(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 14 : 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.13)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? activeColor : inactiveColor,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: activeColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _CenterAddButton({
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected
              ? AppColors.goldGradient
              : AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (selected ? AppColors.vaultGold : AppColors.colorBtn)
                  .withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 22),
            SizedBox(width: 4),
            Text(
              AppStrings.navAdd,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
