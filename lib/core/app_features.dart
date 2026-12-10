import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/core/app_colors.dart';
import 'package:vault_quest/core/app_text.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/repository/auth.dart';

/// Centralized reusable business & UI helper features shared across screens.
class AppFeatures {
  AppFeatures._();

  static const List<String> supportedCurrencies = [
    '¥',
    '\$',
    '€',
    '£',
    '৳',
    '₹',
  ];

  static String currentUserEmail() =>
      Auth().currentUser?.email ?? LocalDatabase.defaultDemoEmail;

  static String formatNumber(num value) =>
      NumberFormat('#,##0').format(value.round());

  static String formatMoney(num amount, [String? currencySymbol]) {
    final sym = currencySymbol ?? LocalDatabase.instance.currencySymbol;
    return '$sym${formatNumber(amount)}';
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'VQ';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static DateTime shiftPeriod(
    DateTime anchorDate,
    TrackingTimeframe timeframe,
    int delta,
  ) {
    switch (timeframe) {
      case TrackingTimeframe.daily:
        return anchorDate.add(Duration(days: delta));
      case TrackingTimeframe.monthly:
        return DateTime(anchorDate.year, anchorDate.month + delta, 1);
      case TrackingTimeframe.yearly:
        return DateTime(anchorDate.year + delta, 1, 1);
    }
  }

  static String formatPeriodLabel(
    DateTime anchorDate,
    TrackingTimeframe timeframe, {
    bool highlightToday = false,
  }) {
    switch (timeframe) {
      case TrackingTimeframe.daily:
        if (highlightToday &&
            VaultGameEngine.dayKey(anchorDate) ==
                VaultGameEngine.dayKey(DateTime.now())) {
          return '${AppStrings.today} • ${DateFormat('MMM d').format(anchorDate)}';
        }
        return DateFormat('yyyy-MM-dd').format(anchorDate);
      case TrackingTimeframe.monthly:
        return DateFormat('MMMM yyyy').format(anchorDate);
      case TrackingTimeframe.yearly:
        return DateFormat('yyyy').format(anchorDate);
    }
  }

  static void showSnackBar(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: backgroundColor ?? AppColors.colorBtn,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          content: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  /// Centralized Daily Spending Limit editor dialog used on Home & Profile.
  static Future<void> showEditDailyBudgetDialog(BuildContext context) async {
    final ctrl = TextEditingController(
      text: LocalDatabase.instance.dailyBudget.toStringAsFixed(0),
    );
    final sym = LocalDatabase.instance.currencySymbol;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.dailySpendingLimit),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            prefixText: '$sym ',
            hintText: '3000',
            helperText: AppStrings.dailyBudgetHelper,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorBtn,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val > 0) {
                await LocalDatabase.instance.setDailyBudget(val);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }
}
