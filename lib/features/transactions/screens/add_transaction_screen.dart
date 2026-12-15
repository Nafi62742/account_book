import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';

class AddTransactionScreen extends StatefulWidget {
  final VoidCallback? onTransactionSaved;

  const AddTransactionScreen({super.key, this.onTransactionSaved});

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

  @override
  void initState() {
    super.initState();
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
    HapticFeedback.selectionClick();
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

    final previewColor = switch (_selectedDataType) {
      2 => AppColors.snackBarGood,
      0 => AppColors.colorBtn,
      _ => AppColors.vaultGold,
    };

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.logEntry,
                          style: AppTextStyles.screenTitle(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.logEntrySubtitle,
                          style: AppTextStyles.subtitle(context),
                        ),
                      ],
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
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: AppColors.colorBtn,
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
                ],
              ),
              const SizedBox(height: 18),

              // Mode Selector Pills (Spending / Vault Save / Income)
              Row(
                children: [
                  AppModePill(
                    label: AppStrings.spending,
                    icon: Icons.shopping_cart_checkout_rounded,
                    selected: _selectedDataType == 1,
                    color: AppColors.colorBtnError,
                    onTap: () => _selectType(1),
                  ),
                  const SizedBox(width: 10),
                  AppModePill(
                    label: AppStrings.vaultSave,
                    icon: Icons.savings_rounded,
                    selected: _selectedDataType == 2,
                    color: AppColors.snackBarGood,
                    onTap: () => _selectType(2),
                  ),
                  const SizedBox(width: 10),
                  AppModePill(
                    label: AppStrings.income,
                    icon: Icons.account_balance_wallet_rounded,
                    selected: _selectedDataType == 0,
                    color: AppColors.colorBtn,
                    onTap: () => _selectType(0),
                  ),
                ],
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        ..._quickChips.map(
                          (chip) => ActionChip(
                            label: Text(
                              '+${AppFeatures.formatNumber(chip)}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryInk(context),
                              ),
                            ),
                            backgroundColor: Theme.of(context)
                                .scaffoldBackgroundColor,
                            side: BorderSide(
                              color: AppColors.borderSubtle(context),
                            ),
                            onPressed: () => _addQuickAmount(chip),
                          ),
                        ),
                        if (_amountController.text.isNotEmpty)
                          ActionChip(
                            label: const Text(
                              AppStrings.clear,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorBtnError,
                              ),
                            ),
                            backgroundColor: AppColors.colorBtnError.withValues(
                              alpha: 0.08,
                            ),
                            side: BorderSide.none,
                            onPressed: () => _amountController.clear(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Live Daily Points Impact Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: previewColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: previewColor.withValues(alpha: 0.30),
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
                      color: switch (_selectedDataType) {
                        2 => AppColors.snackBarGood,
                        0 => AppColors.colorBtn,
                        _ => AppColors.vaultGoldDark,
                      },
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
              const SizedBox(height: 18),

              // Category Grid
              Text(
                AppStrings.category,
                style: AppTextStyles.cardTitle(context),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categoriesForType(_selectedDataType).length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.96,
                ),
                itemBuilder: (context, idx) {
                  final selected = _selectedCategory == idx;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selectedCategory = idx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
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
                            categoryIconFor(_selectedDataType, idx),
                            size: 22,
                            color: selected ? Colors.white : AppColors.colorBtn,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            categoryNameFor(_selectedDataType, idx),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.primaryInk(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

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
                label: _selectedDataType == 2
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
