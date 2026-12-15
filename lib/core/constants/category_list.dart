import 'package:flutter/material.dart';

List<String> categoryData = [
  'Food',
  'Transport',
  'Medicine',
  'Movie',
  'Travel expenses',
  'Shopping',
  'Bills & Rent',
  'Vault Savings',
];

List<IconData> categoryIcons = const [
  Icons.restaurant_rounded,
  Icons.directions_transit_rounded,
  Icons.medical_services_rounded,
  Icons.movie_rounded,
  Icons.flight_takeoff_rounded,
  Icons.shopping_bag_rounded,
  Icons.receipt_long_rounded,
  Icons.savings_rounded,
];

List<String> typeData = ['Income', 'Spending', 'Vault Save'];

/// Where income comes from. Income entries use these instead of the
/// spending categories; Spending and Vault Save share [categoryData].
List<String> incomeCategoryData = [
  'Salary',
  'Allowance',
  'Business',
  'Freelance',
  'Investment',
  'Gift',
  'Refund',
  'Other income',
];

List<IconData> incomeCategoryIcons = const [
  Icons.work_rounded,
  Icons.account_balance_wallet_rounded,
  Icons.storefront_rounded,
  Icons.laptop_mac_rounded,
  Icons.trending_up_rounded,
  Icons.card_giftcard_rounded,
  Icons.replay_rounded,
  Icons.more_horiz_rounded,
];

/// Category names for an entry type (0 = Income, 1 = Spending, 2 = Vault Save).
List<String> categoriesForType(int? datatype) =>
    datatype == 0 ? incomeCategoryData : categoryData;

List<IconData> _iconsForType(int? datatype) =>
    datatype == 0 ? incomeCategoryIcons : categoryIcons;

/// Category index clamped to the list for [datatype].
int clampCategory(int? datatype, int? index) =>
    (index ?? 0).clamp(0, categoriesForType(datatype).length - 1);

String categoryNameFor(int? datatype, int? index) =>
    categoriesForType(datatype)[clampCategory(datatype, index)];

IconData categoryIconFor(int? datatype, int? index) =>
    _iconsForType(datatype)[clampCategory(datatype, index)];

/// Index of "Vault Savings" in [categoryData].
const int vaultSavingsCategory = 7;

/// Categories the player can pick for [datatype], as indexes into
/// [categoriesForType]. Vault Save entries always go under "Vault Savings",
/// so Spending doesn't offer it (that's what Vault Save is for).
List<int> selectableCategories(int? datatype) => switch (datatype) {
  0 => [for (var i = 0; i < incomeCategoryData.length; i++) i],
  2 => const [vaultSavingsCategory],
  _ => [
    for (var i = 0; i < categoryData.length; i++)
      if (i != vaultSavingsCategory) i,
  ],
};

/// Category picked by default when switching to an entry type.
int defaultCategoryForType(int datatype) =>
    datatype == 2 ? vaultSavingsCategory : 0;
