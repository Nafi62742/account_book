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

List<String> typeData = [
  'Income',
  'Spending',
  'Vault Save',
];

IconData categoryIconFor(int index) {
  if (index < 0 || index >= categoryIcons.length) {
    return Icons.category_rounded;
  }
  return categoryIcons[index];
}
