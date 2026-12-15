import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/features/home/controllers/home_controller.dart';

/// Opens the edit screen for [item], the same way tapping it on Home does.
Future<void> openEntryDetails(
  BuildContext context,
  Accounts item, {
  int index = 0,
}) async {
  final home = Get.put(HomeController());
  final date = item.date ?? '';
  home.id = item.id;
  home.index = index;
  home.date = date.length >= 10 ? date.substring(0, 10) : date;
  home.category = clampCategory(item.datatype, item.category);
  home.datatype = (item.datatype ?? 0).clamp(0, typeData.length - 1);
  home.memo = item.memo ?? '';
  home.amount = item.amount ?? 0;
  await Navigator.pushNamed(context, RoutesName.detailsPage);
}

/// Every word typed must appear somewhere in the entry.
bool entryMatchesSearch(Accounts e, List<String> words) {
  if (words.isEmpty) return true;
  final parsed = DateTime.tryParse(e.date ?? '');
  final haystack = [
    e.memo ?? '',
    categoryNameFor(e.datatype, e.category),
    typeData[(e.datatype ?? 1).clamp(0, typeData.length - 1)],
    '${e.amount ?? ''}',
    e.date ?? '',
    if (parsed != null) DateFormat('MMMM EEEE').format(parsed),
  ].join(' ').toLowerCase();
  return words.every(haystack.contains);
}

/// Search every entry by memo, category, type, amount or date.
class SearchEntriesScreen extends StatefulWidget {
  const SearchEntriesScreen({super.key});

  @override
  State<SearchEntriesScreen> createState() => _SearchEntriesScreenState();
}

class _SearchEntriesScreenState extends State<SearchEntriesScreen> {
  final TextEditingController _query = TextEditingController();
  List<Accounts> _all = [];

  /// null = every type, otherwise 0 Income, 1 Spending, 2 Vault Save.
  int? _type;

  @override
  void initState() {
    super.initState();
    _load();
    LocalDatabase.instance.dataVersion.addListener(_load);
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_load);
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    items.sort((a, b) => (b.date ?? '').compareTo(a.date ?? ''));
    if (!mounted) return;
    setState(() => _all = items);
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final words = _query.text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final results = _all
        .where((e) => _type == null || e.datatype == _type)
        .where((e) => entryMatchesSearch(e, words))
        .toList();

    double total(int type) => results
        .where((e) => e.datatype == type)
        .fold(0.0, (s, e) => s + (e.amount ?? 0));

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.primaryInk(context),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _query,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: AppStrings.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: AppStrings.clear,
                                onPressed: _query.clear,
                                icon: const Icon(Icons.close_rounded),
                              ),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(
                    label: AppStrings.all,
                    selected: _type == null,
                    onTap: () => setState(() => _type = null),
                  ),
                  for (var i = 0; i < typeData.length; i++)
                    _FilterChip(
                      label: typeData[i],
                      selected: _type == i,
                      color: AppColors.typeColor(i),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _type = _type == i ? null : i);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                [
                  '${results.length} ${results.length == 1 ? 'entry' : 'entries'}',
                  if (total(0) > 0)
                    'in ${AppFeatures.formatMoney(total(0), sym)}',
                  if (total(1) > 0)
                    'spent ${AppFeatures.formatMoney(total(1), sym)}',
                  if (total(2) > 0)
                    'vaulted ${AppFeatures.formatMoney(total(2), sym)}',
                ].join(' • '),
                style: AppTextStyles.caption(context),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: AppColors.subtleInk(context),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.noSearchResults,
                            style: AppTextStyles.subtitle(context),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _ResultTile(
                        entry: results[i],
                        sym: sym,
                        onTap: () => openEntryDetails(context, results[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color = AppColors.colorBtn,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.14)
                : AppColors.surfaceCard(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? color : AppColors.borderSubtle(context),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? color : AppColors.primaryInk(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final Accounts entry;
  final String sym;
  final VoidCallback onTap;

  const _ResultTile({
    required this.entry,
    required this.sym,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final catIdx = clampCategory(entry.datatype, entry.category);
    final color = AppColors.typeColor(entry.datatype);
    final parsed = DateTime.tryParse(entry.date ?? '');
    final dateText = parsed == null
        ? (entry.date ?? '')
        : DateFormat('EEE, MMM d, y').format(parsed);
    final memo = (entry.memo ?? '').trim();
    final prefix = entry.datatype == 1 ? '-' : '+';

    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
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
                  style: AppTextStyles.cardTitle(context),
                ),
                const SizedBox(height: 2),
                Text(
                  memo.isEmpty ? dateText : '$memo • $dateText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$prefix${AppFeatures.formatMoney(entry.amount ?? 0, sym)}',
            style: AppTextStyles.amountValue(color),
          ),
        ],
      ),
    );
  }
}
