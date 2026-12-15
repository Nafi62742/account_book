import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/features/profile/controllers/profile_controller.dart';
import 'package:vault_quest/features/profile/widgets/google_sheet_sync_card.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/main.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';
import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/core/utils/utils.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final ProfileController _controller = Get.put(ProfileController());
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  bool _loading = true;
  UserModel? _user;
  List<Accounts> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadProfile();
    LocalDatabase.instance.dataVersion.addListener(_loadProfile);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadProfile);
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = await _controller.getuserData();
    final email = AppFeatures.currentUserEmail();
    final txs = await LocalDatabase.instance.getTransactions(email: email);

    if (!mounted) return;
    setState(() {
      _user = user;
      _transactions = txs;
      _nameController.text = user?.fullName ?? AppStrings.defaultUserName;
      _emailController.text = user?.email ?? email;
      _dobController.text = user?.dob ?? '';
      _loading = false;
    });
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _saveAccountInfo() async {
    final updated = UserModel(
      id: _user?.id,
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      dob: _dobController.text.trim(),
    );
    try {
      await _controller.updateRecord(updated);
    } catch (e) {
      if (!mounted) return;
      AppFeatures.showSnackBar(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppColors.snackBarBad,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    AppFeatures.showSnackBar(
      context,
      AppStrings.profileUpdated,
      backgroundColor: AppColors.snackBarGood,
    );
  }

  Future<void> _signOut() async {
    await Auth().signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      RoutesName.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sym = LocalDatabase.instance.currencySymbol;
    final budget = LocalDatabase.instance.dailyBudget;
    final isDark = LocalDatabase.instance.isDarkMode;

    final snapshot = VaultGameEngine.buildSnapshot(
      allTransactions: _transactions,
      budgets: LocalDatabase.instance.budgetSchedule,
      claimedQuests: LocalDatabase.instance.claimedQuests,
    );

    final displayName = _user?.fullName?.trim().isNotEmpty == true
        ? _user!.fullName!
        : AppStrings.defaultUserName;
    final displayEmail = _user?.email ?? LocalDatabase.defaultDemoEmail;

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(
                child: SpinKitCircle(color: AppColors.colorPrime, size: 48),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.vaultProfile,
                          style: AppTextStyles.screenTitle(context),
                        ),
                        IconButton(
                          tooltip: AppStrings.signOut,
                          onPressed: _signOut,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.colorBtnError,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Royal Blue Gradient Vault Status Hero Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: gradientEffect().copyWith(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.colorPrime.withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.vaultGoldBright,
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  AppFeatures.initials(displayName),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displayEmail,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.vaultGoldBright
                                            .withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        'Lv.${snapshot.level} • ${snapshot.vaultTierName}',
                                        style: const TextStyle(
                                          color: AppColors.vaultGoldSoft,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Preferences & Goals Card
                    Text(
                      AppStrings.vaultSettings,
                      style: AppTextStyles.sectionTitle(context),
                    ),
                    const SizedBox(height: 10),
                    AppSurfaceCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 16,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.shield_rounded,
                              color: AppColors.colorBtn,
                            ),
                            title: Text(
                              AppStrings.dailySpendingLimit,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            subtitle: Text(
                              AppFeatures.formatMoney(budget, sym),
                              style: AppTextStyles.subtitle(context),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                AppFeatures.showEditDailyBudgetDialog(context),
                          ),
                          const Divider(height: 1),
                          // Label on its own line, options below it, so
                          // neither gets squeezed or wrapped.
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.currency_exchange_rounded,
                                      color: AppColors.colorBtn,
                                    ),
                                    const SizedBox(width: 14),
                                    Text(
                                      AppStrings.currency,
                                      style: AppTextStyles.cardTitle(context),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    for (final c
                                        in AppFeatures.supportedCurrencies)
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          child: _CurrencyOption(
                                            symbol: c,
                                            selected: c == sym,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            secondary: const Icon(
                              Icons.dark_mode_rounded,
                              color: AppColors.colorBtn,
                            ),
                            title: Text(
                              AppStrings.darkNavyTheme,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            value: isDark,
                            activeThumbColor: AppColors.blackAccent,
                            onChanged: (val) async {
                              await LocalDatabase.instance.setDarkMode(val);
                              if (!context.mounted) return;
                              MyApp.setThemeMode(
                                context,
                                val ? ThemeMode.dark : ThemeMode.light,
                              );
                            },
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.file_download_outlined,
                              color: AppColors.colorBtn,
                            ),
                            title: Text(
                              AppStrings.exportCsv,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            subtitle: Text(
                              AppStrings.exportCsvSubtitle,
                              style: AppTextStyles.subtitle(context),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                AppFeatures.showExportCsvDialog(context),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.file_upload_outlined,
                              color: AppColors.snackBarGood,
                            ),
                            title: Text(
                              AppStrings.importCsv,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            subtitle: Text(
                              AppStrings.importCsvSubtitle,
                              style: AppTextStyles.subtitle(context),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                AppFeatures.showImportCsvDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    const GoogleSheetSyncCard(),
                    const SizedBox(height: 16),

                    // Clean Expandable Account Details Section
                    AppSurfaceCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 16,
                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: const Icon(
                            Icons.manage_accounts_rounded,
                            color: AppColors.colorBtn,
                          ),
                          title: Text(
                            AppStrings.editAccountInfo,
                            style: AppTextStyles.cardTitle(context),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          children: [
                            TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: AppStrings.fullName,
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: AppStrings.email,
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _dobController,
                              readOnly: true,
                              onTap: _pickDob,
                              decoration: const InputDecoration(
                                labelText: AppStrings.dateOfBirth,
                                prefixIcon: Icon(Icons.cake_outlined),
                              ),
                            ),
                            const SizedBox(height: 14),
                            AppGradientButton(
                              label: AppStrings.saveAccountChanges,
                              verticalPadding: 13,
                              onTap: _saveAccountInfo,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CurrencyOption extends StatelessWidget {
  final String symbol;
  final bool selected;

  const _CurrencyOption({required this.symbol, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Currency $symbol',
      child: GestureDetector(
        onTap: () async {
          if (selected) return;
          HapticFeedback.lightImpact();
          await LocalDatabase.instance.setCurrencySymbol(symbol);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected ? AppColors.buttonGradient : null,
            color: selected ? null : Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : AppColors.borderSubtle(context),
            ),
          ),
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppColors.primaryInk(context),
            ),
          ),
        ),
      ),
    );
  }
}
