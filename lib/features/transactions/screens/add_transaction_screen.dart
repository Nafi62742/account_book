import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';

/// Log a new entry, or edit one when [existing] is given. Adding and
/// editing share this one form.
class AddTransactionScreen extends StatefulWidget {
  final VoidCallback? onTransactionSaved;

  /// The entry to edit. Null when logging a new one.
  final Accounts? existing;

  const AddTransactionScreen({
    super.key,
    this.onTransactionSaved,
    this.existing,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  final FocusNode _amountFocus = FocusNode();

  DateTime _selectedDate = DateTime.now();
  int _selectedDataType = 1; // 0 = Income, 1 = Spending, 2 = Vault Save
  int _selectedCategory = 0;

  List<Accounts> _todayItems = [];
  double _streakMultiplier = 1.0;

  static const _quickChips = [100, 500, 1000, 5000];

  /// Order of the type tabs: Spending, Income, Vault Save.
  static const _typeOrder = [1, 0, 2];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _selectedDataType = (e.datatype ?? 1).clamp(0, typeData.length - 1);
      _selectedCategory = clampCategory(_selectedDataType, e.category);
      _selectedDate = DateTime.tryParse(e.date ?? '') ?? DateTime.now();
      _amountController.text = '${e.amount ?? ''}';
      _memoController.text = e.memo ?? '';
    }
    _loadContext();
    LocalDatabase.instance.dataVersion.addListener(_loadContext);
    _amountController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadContext);
    _amountController.dispose();
    _memoController.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  Future<void> _loadContext() async {
    final all = await LocalDatabase.instance.getTransactions(
      email: AppFeatures.currentUserEmail(),
    );
    final todayKey = VaultGameEngine.dayKey(DateTime.now());
    final todayList = all
        .where((t) => (t.date ?? '').startsWith(todayKey))
        .toList();
    final snapshot = VaultGameEngine.buildSnapshot(
      allTransactions: all,
      budgets: LocalDatabase.instance.budgetSchedule,
      claimedQuests: LocalDatabase.instance.claimedQuests,
    );
    if (!mounted) return;
    setState(() {
      _todayItems = todayList;
      _streakMultiplier = snapshot.streakMultiplier;
    });
  }

  /// Switches between Spending, Vault Save and Income. Each type has its own
  /// categories, so the category resets to that type's default.
  void _selectType(int datatype) {
    if (datatype == _selectedDataType) return;
    setState(() {
      _selectedDataType = datatype;
      _selectedCategory = defaultCategoryForType(datatype);
    });
  }

  void _addQuickAmount(int delta) {
    HapticFeedback.lightImpact();
    final current = int.tryParse(_amountController.text.trim()) ?? 0;
    final next = current + delta;
    _amountController.text = next.toString();
    _amountController.selection = TextSelection.fromPosition(
      TextPosition(offset: _amountController.text.length),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  bool get _editing => widget.existing != null;

  Future<void> _deleteEntry() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteEntryTitle),
        content: const Text(AppStrings.deleteEntryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              AppStrings.delete,
              style: TextStyle(color: AppColors.colorBtnError),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalDatabase.instance.deleteTransaction(id);
    if (!mounted) return;
    AppFeatures.showSnackBar(
      context,
      AppStrings.entryDeleted,
      backgroundColor: AppColors.snackBarBad,
    );
    Navigator.of(context).pop();
  }

  Future<void> _saveTransaction() async {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      AppFeatures.showSnackBar(
        context,
        AppStrings.invalidAmountError,
        backgroundColor: AppColors.snackBarBad,
      );
      return;
    }

    if (_editing) {
      final e = widget.existing!;
      await LocalDatabase.instance.updateTransaction(
        Accounts(
          id: e.id,
          datatype: _selectedDataType,
          email: e.email ?? AppFeatures.currentUserEmail(),
          date: DateFormat('yyyy-MM-dd').format(_selectedDate),
          category: _selectedCategory,
          amount: amount,
          memo: _memoController.text.trim(),
        ),
      );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      AppFeatures.showSnackBar(
        context,
        AppStrings.entryUpdated,
        backgroundColor: AppColors.snackBarGood,
      );
      Navigator.of(context).pop();
      return;
    }

    final deltaPts = VaultGameEngine.previewPointsDelta(
      todayItems: _todayItems,
      dailyBudget: LocalDatabase.instance.dailyBudget,
      datatype: _selectedDataType,
      amount: amount,
      streakMultiplier: _streakMultiplier,
    );

    final entry = Accounts(
      datatype: _selectedDataType,
      email: AppFeatures.currentUserEmail(),
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      category: _selectedCategory,
      amount: amount,
      memo: _memoController.text.trim(),
    );

    await LocalDatabase.instance.addTransaction(entry);
    HapticFeedback.mediumImpact();

    if (!mounted) return;
    _amountController.clear();
    _memoController.clear();

    final formatted = AppFeatures.formatMoney(amount);
    final String message;
    if (_selectedDataType == 2 && deltaPts > 0) {
      message = 'Vault Saved $formatted! +$deltaPts Vault Points earned!';
    } else if (_selectedDataType == 0) {
      message =
          '${categoryNameFor(0, _selectedCategory)} income of $formatted added!';
    } else {
      message = 'Spending $formatted logged.';
    }

    AppFeatures.showSnackBar(
      context,
      message,
      backgroundColor: _selectedDataType == 2
          ? AppColors.snackBarGood
          : AppColors.colorBtn,
    );

    widget.onTransactionSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final budget = LocalDatabase.instance.dailyBudget;
    final typeAccent = AppColors.typeColor(_selectedDataType);
    final accent = AppColors.activeAccent(context);
    final enteredAmount = int.tryParse(_amountController.text.trim()) ?? 0;
    final isToday =
        VaultGameEngine.dayKey(_selectedDate) ==
        VaultGameEngine.dayKey(DateTime.now());

    final previewDelta = (enteredAmount > 0 && isToday)
        ? VaultGameEngine.previewPointsDelta(
            todayItems: _todayItems,
            dailyBudget: budget,
            datatype: _selectedDataType,
            amount: enteredAmount,
            streakMultiplier: _streakMultiplier,
          )
        : 0;

    final todayBefore = VaultGameEngine.evaluateDay(
      date: DateTime.now(),
      dayItems: _todayItems,
      dailyBudget: budget,
      streakMultiplier: _streakMultiplier,
    );
    final hint = _hintText(
      sym: sym,
      enteredAmount: enteredAmount,
      previewDelta: previewDelta,
      todayBefore: todayBefore,
      isToday: isToday,
    );
    final overLimit =
        _selectedDataType == 1 &&
        isToday &&
        enteredAmount > todayBefore.budgetRemaining;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: close, title, and delete when editing.
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.primaryInk(context),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _editing ? AppStrings.editEntry : AppStrings.logEntry,
                      style: AppTextStyles.screenTitle(context),
                    ),
                  ),
                  if (_editing)
                    IconButton(
                      tooltip: AppStrings.delete,
                      onPressed: _deleteEntry,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.colorBtnError,
                      ),
                    ),
                ],
              ),
            ),

            // The form scrolls; the save button below stays in view, above
            // the keyboard when it is open.
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSegmentedTabs(
                        labels: const [
                          AppStrings.spending,
                          AppStrings.income,
                          AppStrings.vaultSave,
                        ],
                        selected: _typeOrder.indexOf(_selectedDataType),
                        onChanged: (i) => _selectType(_typeOrder[i]),
                      ),
                      const SizedBox(height: 16),

                      // Amount: the whole card focuses the field.
                      AppSurfaceCard(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        borderRadius: 18,
                        borderColor: typeAccent.withValues(alpha: 0.35),
                        borderWidth: 1.5,
                        onTap: _amountFocus.requestFocus,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.amount,
                              style: AppTextStyles.caption(context),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  sym,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: typeAccent,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _amountController,
                                    focusNode: _amountFocus,
                                    autofocus: !_editing,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(9),
                                    ],
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryInk(context),
                                      fontFeatures: AppTextStyles.tabular,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      hintStyle: TextStyle(
                                        fontSize: 34,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.subtleInk(context)
                                            .withValues(alpha: 0.4),
                                      ),
                                      filled: false,
                                      isDense: true,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 4,
                                          ),
                                    ),
                                  ),
                                ),
                                if (_amountController.text.isNotEmpty)
                                  IconButton(
                                    tooltip: AppStrings.clear,
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _amountController.clear,
                                    icon: Icon(
                                      Icons.cancel_rounded,
                                      size: 20,
                                      color: AppColors.subtleInk(context),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (final chip in _quickChips)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      child: _QuickAmountButton(
                                        label:
                                            '+${AppFeatures.formatNumber(chip)}',
                                        onTap: () => _addQuickAmount(chip),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (hint != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              overLimit
                                  ? Icons.error_outline_rounded
                                  : Icons.info_outline_rounded,
                              size: 16,
                              color: overLimit
                                  ? AppColors.colorBtnError
                                  : accent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                hint,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: overLimit
                                      ? AppColors.colorBtnError
                                      : AppColors.subtleInk(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Category. Vault Save always files under "Vault
                      // Savings", so it has nothing to pick.
                      if (_selectedDataType != 2) ...[
                        Text(
                          AppStrings.category,
                          style: AppTextStyles.cardTitle(context),
                        ),
                        const SizedBox(height: 10),
                        _CategoryChips(
                          datatype: _selectedDataType,
                          selected: _selectedCategory,
                          onSelected: (idx) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedCategory = idx);
                          },
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Date and note.
                      AppSurfaceCard(
                        padding: EdgeInsets.zero,
                        borderRadius: 14,
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(
                                Icons.calendar_today_rounded,
                                color: accent,
                                size: 20,
                              ),
                              title: Text(
                                AppStrings.date,
                                style: AppTextStyles.cardTitle(context),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    isToday
                                        ? AppStrings.today
                                        : DateFormat('EEE, MMM d')
                                              .format(_selectedDate),
                                    style: AppTextStyles.subtitle(context),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.subtleInk(context),
                                  ),
                                ],
                              ),
                              onTap: _pickDate,
                            ),
                            const Divider(height: 1),
                            TextField(
                              controller: _memoController,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                hintText: AppStrings.memoHint,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                prefixIcon: Icon(
                                  Icons.edit_note_rounded,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Save, always visible.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: enteredAmount > 0 ? 1 : 0.55,
                child: AppGradientButton(
                  label: _editing
                      ? AppStrings.saveChanges
                      : _selectedDataType == 2
                      ? AppStrings.saveToVault
                      : _selectedDataType == 0
                      ? AppStrings.addIncome
                      : AppStrings.saveSpending,
                  icon: _selectedDataType == 2
                      ? Icons.savings_rounded
                      : Icons.check_circle_rounded,
                  gradient: _selectedDataType == 2
                      ? AppColors.vaultSaveGradient
                      : AppColors.primaryGradient,
                  shadowColor: _selectedDataType == 2
                      ? AppColors.snackBarGood
                      : AppColors.colorBtn,
                  onTap: _saveTransaction,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One short line under the amount: what this entry does to today.
  /// Null when there is nothing useful to say (an entry for another day).
  String? _hintText({
    required String sym,
    required int enteredAmount,
    required int previewDelta,
    required DailySavingBreakdown todayBefore,
    required bool isToday,
  }) {
    if (_selectedDataType == 0) return AppStrings.incomeHint;
    if (!isToday) return null;
    if (_selectedDataType == 2) {
      return previewDelta > 0
          ? '+$previewDelta Vault Points today'
          : AppStrings.vaultSaveHint;
    }
    final left = todayBefore.budgetRemaining;
    if (enteredAmount <= 0) {
      return "${AppFeatures.formatMoney(left, sym)} left in today's limit";
    }
    final after = left - enteredAmount;
    if (after < 0) {
      return "${AppFeatures.formatMoney(-after, sym)} over today's limit";
    }
    return '${AppFeatures.formatMoney(after, sym)} left today after this';
  }
}

class _QuickAmountButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAmountButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColors.borderSubtle(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryInk(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Every category the player can pick for [datatype], as wrapping chips,
/// so all of them are visible without scrolling sideways.
class _CategoryChips extends StatelessWidget {
  final int datatype;
  final int selected;
  final ValueChanged<int> onSelected;

  const _CategoryChips({
    required this.datatype,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.activeAccent(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final idx in selectableCategories(datatype))
          _CategoryChip(
            icon: categoryIconFor(datatype, idx),
            label: categoryNameFor(datatype, idx),
            selected: idx == selected,
            accent: accent,
            onTap: () => onSelected(idx),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.buttonGradient : null,
            color: selected ? null : AppColors.surfaceCard(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : AppColors.borderSubtle(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : accent),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : AppColors.primaryInk(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
