import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vault_quest/core/theme/app_colors.dart';
import 'package:vault_quest/core/theme/app_text.dart';
import 'package:vault_quest/core/services/csv_service.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';

/// Centralized reusable business & UI helper features shared across screens.
class AppFeatures {
  AppFeatures._();

  static const List<String> supportedCurrencies = [
    '৳',
    '\$',
    '€',
    '£',
    '¥',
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

  /// Whether files can be written to a user-chosen path (desktop only).
  /// On Android and iOS app folders are hidden from the user, so exports go
  /// through the system share sheet instead.
  static bool get _canSaveToPath =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  static bool get _canShareFile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String _exportFileName() =>
      'vaultquest_expenses_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

  static Future<String> _defaultExportPath() async {
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= await getApplicationDocumentsDirectory();
    return '${dir.path}${Platform.pathSeparator}${_exportFileName()}';
  }

  /// Writes [csv] to a temporary file and opens the system share sheet so the
  /// user can save it to Files/Drive, email it, etc.
  static Future<void> _shareCsvFile(
    BuildContext buttonContext,
    String csv,
  ) async {
    // iPad needs an anchor rectangle for the share popover; read it before
    // any await so the button's context is still current.
    Rect? origin;
    final box = buttonContext.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      origin = box.localToGlobal(Offset.zero) & box.size;
    }

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}${_exportFileName()}',
    );
    await file.writeAsString(csv);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'VaultQuest expenses',
        sharePositionOrigin: origin,
      ),
    );
  }

  /// Centralized CSV Export dialog: copy to clipboard everywhere, share the
  /// file on Android/iOS, or save it to a path on desktop.
  static Future<void> showExportCsvDialog(BuildContext context) async {
    final txs = await LocalDatabase.instance.getTransactions(
      email: currentUserEmail(),
    );
    final csv = CsvService.exportTransactions(txs);
    final pathCtrl = TextEditingController(
      text: _canSaveToPath ? await _defaultExportPath() : '',
    );

    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.exportCsv),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${txs.length} entries ready to export.',
                  style: AppTextStyles.subtitle(ctx),
                ),
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 160),
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard(ctx),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle(ctx)),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      csv,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        color: AppColors.primaryInk(ctx),
                      ),
                    ),
                  ),
                ),
                if (_canSaveToPath) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: pathCtrl,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      labelText: 'Export file path (.csv)',
                      isDense: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              HapticFeedback.lightImpact();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!context.mounted) return;
              showSnackBar(
                context,
                'Copied ${txs.length} CSV entries to clipboard',
                backgroundColor: AppColors.snackBarGood,
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text(AppStrings.copyCsv),
          ),
          if (_canShareFile)
            Builder(
              builder: (buttonCtx) => ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorBtn,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  try {
                    await _shareCsvFile(buttonCtx, csv);
                    HapticFeedback.mediumImpact();
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (!context.mounted) return;
                    showSnackBar(
                      context,
                      'Could not share file: $e',
                      backgroundColor: AppColors.snackBarBad,
                    );
                  }
                },
                icon: const Icon(Icons.ios_share_rounded, size: 16),
                label: const Text(AppStrings.shareCsvFile),
              ),
            ),
          if (_canSaveToPath)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.colorBtn,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  final targetPath = pathCtrl.text.trim();
                  final file = File(targetPath);
                  await file.parent.create(recursive: true);
                  await file.writeAsString(csv);
                  HapticFeedback.mediumImpact();
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (!context.mounted) return;
                  showSnackBar(
                    context,
                    'Saved CSV to $targetPath',
                    backgroundColor: AppColors.snackBarGood,
                    duration: const Duration(seconds: 4),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  showSnackBar(
                    context,
                    'Could not write file: $e',
                    backgroundColor: AppColors.snackBarBad,
                  );
                }
              },
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text(AppStrings.saveCsvFile),
            ),
        ],
      ),
    );
  }

  /// Centralized CSV Import dialog (paste CSV text or load from .csv file path).
  static Future<void> showImportCsvDialog(BuildContext context) async {
    final csvCtrl = TextEditingController();
    final pathCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.importCsv),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Format: ${CsvService.headerRow}',
                  style: AppTextStyles.caption(ctx),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: pathCtrl,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'Optional .csv file path',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () async {
                        final path = pathCtrl.text.trim();
                        if (path.isEmpty) return;
                        try {
                          final content = await File(path).readAsString();
                          csvCtrl.text = content;
                        } catch (e) {
                          if (!ctx.mounted) return;
                          showSnackBar(
                            context,
                            'Could not read file: $e',
                            backgroundColor: AppColors.snackBarBad,
                          );
                        }
                      },
                      child: const Text(AppStrings.loadFile),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: csvCtrl,
                  maxLines: 6,
                  style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                    hintText: '2026-12-10,Spending,Food,450,Coffee\n2026-12-10,Vault Save,Vault Savings,2000,Daily save',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final data = await Clipboard.getData(Clipboard.kTextPlain);
              if (data?.text != null && data!.text!.trim().isNotEmpty) {
                csvCtrl.text = data.text!;
              }
            },
            icon: const Icon(Icons.paste_rounded, size: 16),
            label: const Text(AppStrings.pasteCsv),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.snackBarGood,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final raw = csvCtrl.text.trim();
              if (raw.isEmpty) {
                showSnackBar(
                  context,
                  'Paste CSV data or load a .csv file first',
                  backgroundColor: AppColors.snackBarBad,
                );
                return;
              }
              final parsed = CsvService.parseTransactions(
                raw,
                email: currentUserEmail(),
              );
              if (parsed.items.isEmpty) {
                showSnackBar(
                  context,
                  'No valid rows found (${parsed.skippedRows} skipped)',
                  backgroundColor: AppColors.snackBarBad,
                );
                return;
              }
              final result = await LocalDatabase.instance.importTransactions(
                parsed.items,
              );
              HapticFeedback.mediumImpact();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              final skippedNote =
                  result.duplicates > 0 || parsed.skippedRows > 0
                  ? ' (${result.duplicates} duplicates, ${parsed.skippedRows} invalid skipped)'
                  : '';
              showSnackBar(
                context,
                'Imported ${result.added} entries$skippedNote',
                backgroundColor: AppColors.snackBarGood,
                duration: const Duration(seconds: 3),
              );
            },
            icon: const Icon(Icons.upload_rounded, size: 16),
            label: const Text(AppStrings.importNow),
          ),
        ],
      ),
    );
  }
}
