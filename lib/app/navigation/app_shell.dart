import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/features/achievements/screens/achievements_screen.dart';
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

  Future<void> _openAddEntry() async {
    HapticFeedback.mediumImpact();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (routeContext) => AddTransactionScreen(
          onTransactionSaved: () => Navigator.of(routeContext).pop(true),
        ),
      ),
    );
    if (saved == true && mounted) _selectTab(0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final inactiveColor = AppColors.navInactive(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final pages = <Widget>[
      const HomePage(),
      const DetailsChart(embedded: true),
      const AchievementsScreen(),
      const MyProfile(),
    ];

    Widget item(int index, IconData icon, String label) => Expanded(
      child: _NavItem(
        icon: icon,
        label: label,
        selected: _currentIndex == index,
        inactiveColor: inactiveColor,
        onTap: () => _selectTab(index),
      ),
    );

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      floatingActionButtonLocation: _RaisedCenterDocked(),
      // Hidden while typing so it doesn't float above the keyboard.
      floatingActionButton: keyboardOpen ? null : _AddFab(onTap: _openAddEntry),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 64,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.navBarBackground(context),
            borderRadius: BorderRadius.circular(24),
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
            children: [
              item(0, Icons.dashboard_rounded, AppStrings.navHome),
              item(1, Icons.pie_chart_rounded, AppStrings.navStats),
              // Room for the round add button floating above the bar.
              const SizedBox(width: _AddFab.size + 8),
              item(2, Icons.emoji_events_rounded, AppStrings.navTrophies),
              item(3, Icons.person_rounded, AppStrings.navProfile),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centers the add button horizontally and lifts it so it sits on the
/// floating nav bar, half above its top edge.
class _RaisedCenterDocked extends FloatingActionButtonLocation {
  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final fab = geometry.floatingActionButtonSize;
    final x = (geometry.scaffoldSize.width - fab.width) / 2;
    // contentBottom is the top edge of the nav bar, so the button's centre
    // sits just below it and the button floats half above the bar.
    final y = geometry.contentBottom - fab.height / 2 + 4;
    return Offset(x, y);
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
    final color = selected ? activeColor : inactiveColor;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? activeColor.withValues(alpha: 0.13)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round add button that floats over the middle of the nav bar.
class _AddFab extends StatelessWidget {
  static const double size = 62;

  final VoidCallback onTap;

  const _AddFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppStrings.addEntryTooltip,
      child: Semantics(
        button: true,
        label: AppStrings.addEntryTooltip,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.colorBtn.withValues(alpha: 0.45),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
