import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/sync/google_auth.dart';
import 'package:vault_quest/data/sync/google_sheets_gateway.dart';
import 'package:vault_quest/data/sync/sheet_sync_service.dart';

/// Profile card to connect, sync and disconnect the optional Google Sheet.
class GoogleSheetSyncCard extends StatelessWidget {
  const GoogleSheetSyncCard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SheetSyncService.instance;
    return AppSurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      borderRadius: 16,
      child: ValueListenableBuilder<int>(
        valueListenable: LocalDatabase.instance.dataVersion,
        builder: (context, _, _) => ValueListenableBuilder<SheetSyncStatus>(
          valueListenable: service.status,
          builder: (context, status, _) =>
              _buildContent(context, service, status),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    SheetSyncService service,
    SheetSyncStatus status,
  ) {
    final db = LocalDatabase.instance;
    final unavailable = GoogleSyncConfig.unavailableReason;
    final sheetId = db.googleSheetId;

    final children = <Widget>[
      Row(
        children: [
          const Icon(Icons.table_chart_rounded, color: AppColors.snackBarGood),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.sheetSync,
              style: AppTextStyles.cardTitle(context),
            ),
          ),
          if (status.isWorking)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
      const SizedBox(height: 8),
    ];

    if (unavailable != null) {
      children.add(Text(unavailable, style: AppTextStyles.subtitle(context)));
    } else if (sheetId == null) {
      children
        ..add(
          Text(
            AppStrings.sheetSyncIntro,
            style: AppTextStyles.subtitle(context),
          ),
        )
        ..add(const SizedBox(height: 12))
        ..add(
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.colorBtn,
                foregroundColor: Colors.white,
              ),
              onPressed: status.isWorking ? null : service.connect,
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text(AppStrings.sheetConnect),
            ),
          ),
        );
    } else {
      children
        ..add(
          Text(
            'Linked to ${db.googleAccountEmail ?? 'Google'}',
            style: AppTextStyles.subtitle(context),
          ),
        )
        ..add(
          Text(
            _lastSynced(db.sheetLastSyncedAt),
            style: AppTextStyles.caption(context),
          ),
        )
        ..add(const SizedBox(height: 12))
        ..add(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.colorBtn,
                  foregroundColor: Colors.white,
                ),
                onPressed: status.isWorking
                    ? null
                    : () => service.syncNow(interactive: true),
                icon: const Icon(Icons.sync_rounded, size: 18),
                label: const Text(AppStrings.sheetSyncNow),
              ),
              OutlinedButton.icon(
                onPressed: () => _copyLink(context, sheetId),
                icon: const Icon(Icons.link_rounded, size: 18),
                label: const Text(AppStrings.sheetCopyLink),
              ),
              TextButton(
                onPressed: status.isWorking
                    ? null
                    : () => _confirmDisconnect(context, service),
                child: const Text(AppStrings.sheetDisconnect),
              ),
            ],
          ),
        );
    }

    final message = status.message;
    if (unavailable == null && message != null && message.isNotEmpty) {
      children
        ..add(const SizedBox(height: 10))
        ..add(
          Text(
            message,
            style: AppTextStyles.caption(context).copyWith(
              color: status.phase == SheetSyncPhase.error
                  ? AppColors.colorBtnError
                  : null,
            ),
          ),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  static String _lastSynced(String? iso) {
    final time = iso == null ? null : DateTime.tryParse(iso)?.toLocal();
    if (time == null) return 'Not synced yet';
    return 'Last synced ${DateFormat('MMM d, HH:mm').format(time)}';
  }

  Future<void> _copyLink(BuildContext context, String sheetId) async {
    await Clipboard.setData(
      ClipboardData(text: GoogleSheetsGateway.spreadsheetUrl(sheetId)),
    );
    if (!context.mounted) return;
    AppFeatures.showSnackBar(
      context,
      AppStrings.sheetLinkCopied,
      backgroundColor: AppColors.snackBarGood,
    );
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    SheetSyncService service,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.sheetDisconnectTitle),
        content: const Text(AppStrings.sheetDisconnectBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.sheetDisconnect),
          ),
        ],
      ),
    );
    if (confirmed == true) await service.disconnect();
  }
}
