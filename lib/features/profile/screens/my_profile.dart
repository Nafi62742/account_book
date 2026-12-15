import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/features/profile/controllers/profile_controller.dart';
import 'package:vault_quest/features/profile/widgets/google_sheet_sync_card.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/core/core.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/main.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';
import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/core/utils/utils.dart';

part 'profile_sub_pages.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final ProfileController _controller = Get.put(ProfileController());

  bool _loading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    LocalDatabase.instance.dataVersion.addListener(_loadProfile);
  }

  @override
  void dispose() {
    LocalDatabase.instance.dataVersion.removeListener(_loadProfile);
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = await _controller.getuserData();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 64),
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
                                    color: Colors.white.withValues(alpha: 0.6),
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AppNavTile(
                      icon: Icons.tune_rounded,
                      title: AppStrings.preferences,
                      subtitle:
                          '${AppFeatures.formatMoney(budget, sym)} a day • '
                          '$sym • '
                          '${isDark ? AppStrings.darkTheme : AppStrings.lightTheme}',
                      onTap: () => _open(const _PreferencesPage()),
                    ),
                    const SizedBox(height: 10),
                    AppNavTile(
                      icon: Icons.cloud_sync_rounded,
                      title: AppStrings.dataAndBackup,
                      subtitle: AppStrings.dataAndBackupSubtitle,
                      onTap: () => _open(const _DataBackupPage()),
                    ),
                    const SizedBox(height: 10),
                    AppNavTile(
                      icon: Icons.manage_accounts_rounded,
                      title: AppStrings.account,
                      subtitle: AppStrings.accountSubtitle,
                      onTap: () => _open(_AccountPage(user: _user)),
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
