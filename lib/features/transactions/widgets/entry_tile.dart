import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/models/accounts.dart';

/// One logged entry, as shown on Home, in Search and in Treasury Analytics.
/// The icon and amount use the entry type's colour (spending red, income
/// blue, vault save teal).
class EntryTile extends StatelessWidget {
  final Accounts entry;
  final String sym;
  final VoidCallback? onTap;

  /// Show the date under the category (off on Home, where every entry is
  /// from today).
  final bool showDate;

  const EntryTile({
    super.key,
    required this.entry,
    required this.sym,
    this.onTap,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final catIdx = clampCategory(entry.datatype, entry.category);
    final color = AppColors.typeColor(entry.datatype);
    final parsed = DateTime.tryParse(entry.date ?? '');
    final dateText = parsed == null
        ? (entry.date ?? '')
        : DateFormat('EEE, MMM d').format(parsed);
    final memo = (entry.memo ?? '').trim();
    final details = [
      if (memo.isNotEmpty) memo,
      if (showDate && dateText.isNotEmpty) dateText,
    ].join(' • ');
    final sign = entry.datatype == 1 ? '−' : '+';

    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              categoryIconFor(entry.datatype, catIdx),
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryNameFor(entry.datatype, catIdx),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle(context),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$sign${AppFeatures.formatMoney(entry.amount ?? 0, sym)}',
            style: AppTextStyles.amountValue(color),
          ),
        ],
      ),
    );
  }
}
