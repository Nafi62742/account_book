import 'package:flutter/material.dart';
import 'package:vault_quest/core/theme/app_colors.dart';

/// Centralized UI copy and labels across VaultQuest.
class AppStrings {
  AppStrings._();

  static const String appName = 'VaultQuest';
  static const String defaultUserName = 'Vault Explorer';

  // Navigation
  static const String navHome = 'Home';
  static const String navStats = 'Stats';
  static const String navProfile = 'Profile';
  static const String navTrophies = 'Trophies';
  static const String addEntryTooltip = 'Add an entry';

  // Timeframes
  static const String daily = 'Daily';
  static const String monthly = 'Monthly';
  static const String yearly = 'Yearly';

  // Transaction Types
  static const String income = 'Income';
  static const String spending = 'Spending';
  static const String vaultSave = 'Vault Save';

  // Home
  static const String leftToSpendToday = 'Left to spend today';
  static const String overLimitToday = 'Over today\'s limit by';
  static const String spent = 'Spent';
  static const String vaulted = 'Vaulted';
  static const String dailySavingQuests = 'Daily Quests';
  static const String todaysEntries = "Today's Entries";
  static const String noEntriesToday = 'Nothing logged today';
  static const String claimPts = 'Claim pts';
  static const String claimed = 'Claimed';
  static const String inProgress = 'In Progress';
  static const String noEntriesHint =
      'Tap the + button below to log spending or boost your Vault!';

  // Add Entry
  static const String logEntry = 'Log Entry';
  static const String editEntry = 'Edit Entry';
  static const String saveChanges = 'Save Changes';
  static const String delete = 'Delete';
  static const String deleteEntryTitle = 'Delete this entry?';
  static const String deleteEntryBody =
      'It will be removed from your history and stats.';
  static const String entryDeleted = 'Entry deleted';
  static const String entryUpdated = 'Entry updated';
  static const String category = 'Category';
  static const String memoHint = 'Add a quick note (optional)';
  static const String saveToVault = 'Save to Vault';
  static const String addIncome = 'Add Income';
  static const String saveSpending = 'Save Spending';
  static const String invalidAmountError =
      'Please enter a valid positive amount';
  static const String clear = 'Clear';
  static const String today = 'Today';

  // Search
  static const String searchEntries = 'Search entries';
  static const String searchHint = 'Memo, category, amount, month…';
  static const String all = 'All';
  static const String noSearchResults = 'No matching entries';

  // Trophy Room
  static const String trophyRoom = 'Trophy Room';
  static const String vaultTiers = 'Vault Tiers';
  static const String personalRecords = 'Personal Records';
  static const String bestDaySaved = 'Best day saved';
  static const String daysCheckedIn = 'Days checked in';
  static const String lifetimeVaulted = 'Lifetime vaulted';
  static const String longestStreak = 'Longest streak';

  // Profile & Settings
  static const String vaultProfile = 'Vault Profile';
  static const String vaultAchievements = 'Vault Achievements';
  static const String preferences = 'Preferences';
  static const String amount = 'Amount';
  static const String date = 'Date';
  static const String incomeHint =
      "Adds to your balance. It doesn't use your daily limit.";
  static const String vaultSaveHint = 'Vault saves earn Vault Points today.';
  static const String darkTheme = 'Dark theme';
  static const String lightTheme = 'Light theme';
  static const String dataAndBackup = 'Data & Backup';
  static const String dataAndBackupSubtitle =
      'CSV export and import, Google Sheets sync';
  static const String account = 'Account';
  static const String accountSubtitle = 'Name, email and date of birth';
  static const String dailySpendingLimit = 'Daily Spending Limit';
  static const String dailyBudgetHelper =
      'Unspent daily budget earns Vault Points!';
  static const String currency = 'Currency';
  static const String darkNavyTheme = 'Dark Navy Theme';
  static const String exportCsv = 'Export Expenses (CSV)';
  static const String exportCsvSubtitle = 'Backup or copy your ledger as CSV';
  static const String importCsv = 'Import Expenses (CSV)';
  static const String importCsvSubtitle = 'Restore from CSV text or file path';

  // Google Sheet sync
  static const String sheetSync = 'Google Sheet sync';
  static const String sheetSyncIntro =
      'Optional. Keep a copy of your entries in a Google Sheet in your Drive '
      'and edit them there. VaultQuest works offline either way.';
  static const String sheetConnect = 'Connect Google account';
  static const String sheetSyncNow = 'Sync now';
  static const String sheetCopyLink = 'Copy sheet link';
  static const String sheetDisconnect = 'Disconnect';
  static const String sheetDisconnectTitle = 'Disconnect Google Sheet?';
  static const String sheetDisconnectBody =
      'Sync stops and you are signed out of Google. Your entries stay in the '
      'app and the sheet stays in your Drive.';
  static const String sheetLinkCopied = 'Sheet link copied';
  static const String copyCsv = 'Copy CSV';
  static const String saveCsvFile = 'Save .csv File';
  static const String shareCsvFile = 'Share .csv File';
  static const String pasteCsv = 'Paste';
  static const String loadFile = 'Load File';
  static const String importNow = 'Import';
  static const String fullName = 'Full Name';
  static const String email = 'Email';
  static const String dateOfBirth = 'Date of Birth';
  static const String saveAccountChanges = 'Save Account Changes';
  static const String profileUpdated = 'Profile updated successfully';
  static const String signOut = 'Sign Out';
  static const String cancel = 'Cancel';
  static const String save = 'Save';

  // Analytics
  static const String treasuryAnalytics = 'Treasury Analytics';
  static const String noEntriesChart = 'No entries for this period';
  static const String netBalance = 'Net balance';
  static const String spendingTrend = 'Spending vs. limit';
  static const String withinLimit = 'Within limit';
  static const String overLimit = 'Over limit';
  static const String dailyLimit = 'Limit';
  static const String breakdown = 'Breakdown';
  static const String entries = 'Entries';
  static const String noCheckInsYet = 'No spending check-ins this period';
  static const String breakdownHint = 'See where your money goes by category';
}

/// Centralized typography styles with tabular numerals for financial/game figures.
class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle screenTitle(BuildContext context) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.primaryInk(context),
  );

  static TextStyle sectionTitle(BuildContext context) => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.primaryInk(context),
  );

  static TextStyle cardTitle(BuildContext context) => TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryInk(context),
  );

  static TextStyle subtitle(BuildContext context) =>
      TextStyle(fontSize: 12.5, color: AppColors.subtleInk(context));

  static TextStyle caption(BuildContext context) => TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: AppColors.subtleInk(context),
  );

  static const TextStyle heroAmount = TextStyle(
    color: Colors.white,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    fontFeatures: tabular,
  );

  static const TextStyle heroMetricValue = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    fontFeatures: tabular,
  );

  static const TextStyle heroMetricLabel = TextStyle(
    color: Colors.white70,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle buttonLabel = TextStyle(
    color: Colors.white,
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
  );

  static TextStyle amountValue(Color color, {double size = 15}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    fontFeatures: tabular,
  );
}
