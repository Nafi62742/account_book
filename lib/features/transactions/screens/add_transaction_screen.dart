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
    final activeAccent = AppColors.typeColor(_selectedDataType);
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

    final previewColor = AppColors.activeAccent(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (Navigator.of(context).canPop()) ...[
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
                  ],
                  Expanded(
                    child: Text(
                      _editing ? AppStrings.editEntry : AppStrings.logEntry,
                      style: AppTextStyles.screenTitle(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.borderSubtle(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: AppColors.activeAccent(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isToday
                                ? AppStrings.today
                                : DateFormat('MMM d').format(_selectedDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryInk(context),
                            ),
                          ),
                        ],
                      ),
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
              const SizedBox(height: 18),

              // Entry type: one segmented control, same as everywhere else.
              AppSegmentedTabs(
                labels: const [
                  AppStrings.spending,
                  AppStrings.income,
                  AppStrings.vaultSave,
                ],
                selected: _typeOrder.indexOf(_selectedDataType),
                onChanged: (i) => _selectType(_typeOrder[i]),
              ),
              const SizedBox(height: 18),

              // Hero Amount Input Card
              AppSurfaceCard(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                borderRadius: 18,
                borderColor: activeAccent.withValues(alpha: 0.35),
                borderWidth: 1.5,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          sym,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: activeAccent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IntrinsicWidth(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryInk(context),
                              fontFeatures: AppTextStyles.tabular,
                            ),
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                color: AppColors.subtleInk(context)
                                    .withValues(alpha: 0.4),
                              ),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Quick amounts in one row; clear sits at the end.
                    Row(
                      children: [
                        for (final chip in _quickChips)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: _QuickAmountButton(
                                label: '+${AppFeatures.formatNumber(chip)}',
                                onTap: () => _addQuickAmount(chip),
                              ),
                            ),
                          ),
                        if (_amountController.text.isNotEmpty)
                          IconButton(
                            tooltip: AppStrings.clear,
                            visualDensity: VisualDensity.compact,
                            onPressed: _amountController.clear,
                            icon: Icon(
                              Icons.backspace_outlined,
                              size: 20,
                              color: AppColors.subtleInk(context),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Live Daily Points Impact Preview (new entries only)
              if (!_editing) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: previewColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: previewColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        switch (_selectedDataType) {
                          2 => Icons.bolt_rounded,
                          0 => Icons.account_balance_wallet_rounded,
                          _ => Icons.shield_rounded,
                        },
                        color: previewColor,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _buildPreviewText(
                            sym: sym,
                            enteredAmount: enteredAmount,
                            previewDelta: previewDelta,
                            todayBefore: todayBefore,
                          ),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryInk(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 12),

              // Category. Vault Save always files under "Vault Savings", so
              // it has nothing to pick.
              if (_selectedDataType != 2) ...[
                Text(
                  AppStrings.category,
                  style: AppTextStyles.cardTitle(context),
                ),
                const SizedBox(height: 10),
                _CategoryGrid(
                  datatype: _selectedDataType,
                  selected: _selectedCategory,
                  onSelected: (idx) {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedCategory = idx);
                  },
                ),
                const SizedBox(height: 18),
              ],

              // Memo
              TextField(
                controller: _memoController,
                decoration: const InputDecoration(
                  hintText: AppStrings.memoHint,
                  prefixIcon: Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.colorBtn,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Centralized Gradient CTA Button
              AppGradientButton(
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
            ],
          ),
        ),
      ),
    );
  }

  String _buildPreviewText({
    required String sym,
    required int enteredAmount,
    required int previewDelta,
    required DailySavingBreakdown todayBefore,
  }) {
    if (_selectedDataType == 2) {
      if (enteredAmount > 0 && previewDelta > 0) {
        return 'Saving ${AppFeatures.formatMoney(enteredAmount, sym)} boosts today by +$previewDelta Vault Points!';
      }
      return 'Direct Vault Saves earn proportional daily points + tier multipliers!';
    }
    if (_selectedDataType == 0) {
      final source = categoryNameFor(0, _selectedCategory);
      if (enteredAmount > 0) {
        return '${AppFeatures.formatMoney(enteredAmount, sym)} from $source '
            'goes into your balance. Income never uses your daily limit.';
      }
      return 'Log money you receive. It adds to your balance, never uses '
          "today's limit, and earns no points on its own.";
    }
    final remainingAfter = todayBefore.budgetRemaining - enteredAmount;
    if (enteredAmount > 0) {
      if (remainingAfter >= 0) {
        final nextPts = (todayBefore.totalPoints + previewDelta).clamp(
          0,
          999999,
        );
        return '${AppFeatures.formatMoney(remainingAfter, sym)} left today • Projected reward: +$nextPts pts';
      }
      return "This exceeds today's daily limit by ${AppFeatures.formatMoney(-remainingAfter, sym)}.";
    }
    return "${AppFeatures.formatMoney(todayBefore.budgetRemaining, sym)} left in today's limit • +${todayBefore.totalPoints} pts projected";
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

/// Four-column grid of the categories the player can pick for [datatype].
class _CategoryGrid extends StatelessWidget {
  final int datatype;
  final int selected;
  final ValueChanged<int> onSelected;

  const _CategoryGrid({
    required this.datatype,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = selectableCategories(datatype);
    const columns = 4;
    final rows = <List<int>>[
      for (var i = 0; i < options.length; i += columns)
        options.sublist(i, (i + columns).clamp(0, options.length)),
    ];

    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            // IntrinsicHeight keeps every tile in a row the same height when
            // one label needs two lines.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < columns; c++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: c < row.length
                            ? _CategoryTile(
                                datatype: datatype,
                                index: row[c],
                                selected: row[c] == selected,
                                onTap: () => onSelected(row[c]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final int datatype;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.datatype,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.activeAccent(context);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.buttonGradient : null,
            color: selected ? null : AppColors.surfaceCard(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : AppColors.borderSubtle(context),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                categoryIconFor(datatype, index),
                size: 22,
                color: selected ? Colors.white : accent,
              ),
              const SizedBox(height: 6),
              Text(
                categoryNameFor(datatype, index),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.15,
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
