part of 'my_profile.dart';

/// Daily limit, currency and theme. Rebuilds whenever a setting changes.
class _PreferencesPage extends StatelessWidget {
  const _PreferencesPage();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: LocalDatabase.instance.dataVersion,
      builder: (context, _, _) {
        final sym = LocalDatabase.instance.currencySymbol;
        final budget = LocalDatabase.instance.dailyBudget;
        final isDark = LocalDatabase.instance.isDarkMode;

        return AppSubPageScaffold(
          title: AppStrings.preferences,
          children: [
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
                    onTap: () => AppFeatures.showEditDailyBudgetDialog(context),
                  ),
                  const Divider(height: 1),
                  // Label on its own line, options below it, so neither gets
                  // squeezed or wrapped.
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
                            for (final c in AppFeatures.supportedCurrencies)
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
                    activeThumbColor: AppColors.cobaltBright,
                    onChanged: (val) async {
                      await LocalDatabase.instance.setDarkMode(val);
                      if (!context.mounted) return;
                      MyApp.setThemeMode(
                        context,
                        val ? ThemeMode.dark : ThemeMode.light,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// CSV export and import, plus the optional Google Sheets sync.
class _DataBackupPage extends StatelessWidget {
  const _DataBackupPage();

  @override
  Widget build(BuildContext context) {
    return AppSubPageScaffold(
      title: AppStrings.dataAndBackup,
      children: [
        AppSurfaceCard(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          child: Column(
            children: [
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
                onTap: () => AppFeatures.showExportCsvDialog(context),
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
                onTap: () => AppFeatures.showImportCsvDialog(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const GoogleSheetSyncCard(),
      ],
    );
  }
}

/// Name, email and date of birth.
class _AccountPage extends StatefulWidget {
  final UserModel? user;

  const _AccountPage({required this.user});

  @override
  State<_AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<_AccountPage> {
  final ProfileController _controller = Get.put(ProfileController());
  late final TextEditingController _nameController = TextEditingController(
    text: widget.user?.fullName ?? AppStrings.defaultUserName,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.user?.email ?? AppFeatures.currentUserEmail(),
  );
  late final TextEditingController _dobController = TextEditingController(
    text: widget.user?.dob ?? '',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final current = DateFormat('dd-MM-yyyy').tryParse(_dobController.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final updated = UserModel(
      id: widget.user?.id,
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
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return AppSubPageScaffold(
      title: AppStrings.account,
      children: [
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: AppStrings.fullName,
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: AppStrings.email,
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dobController,
          readOnly: true,
          onTap: _pickDob,
          decoration: const InputDecoration(
            labelText: AppStrings.dateOfBirth,
            prefixIcon: Icon(Icons.cake_outlined),
          ),
        ),
        const SizedBox(height: 20),
        AppGradientButton(
          label: AppStrings.saveAccountChanges,
          verticalPadding: 13,
          onTap: _save,
        ),
      ],
    );
  }
}
