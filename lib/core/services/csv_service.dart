import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/core/constants/category_list.dart';

class CsvImportResult {
  final List<Accounts> items;
  final int skippedRows;
  final List<String> warnings;

  const CsvImportResult({
    required this.items,
    required this.skippedRows,
    required this.warnings,
  });
}

/// Centralized RFC 4180 CSV serializer and parser for VaultQuest transactions.
class CsvService {
  CsvService._();

  static const String headerRow = 'Date,Type,Category,Amount,Memo';

  static String exportTransactions(List<Accounts> transactions) {
    final sorted = List<Accounts>.from(transactions)
      ..sort((a, b) => (a.date ?? '').compareTo(b.date ?? ''));

    final buffer = StringBuffer()..writeln(headerRow);
    for (final tx in sorted) {
      final date = (tx.date ?? '').trim();
      final typeIdx = (tx.datatype ?? 1).clamp(0, typeData.length - 1);
      final amount = tx.amount ?? 0;
      final memo = tx.memo ?? '';

      buffer.writeln(
        [
          _escapeField(date),
          _escapeField(typeData[typeIdx]),
          _escapeField(categoryNameFor(typeIdx, tx.category)),
          amount.toString(),
          _escapeField(memo),
        ].join(','),
      );
    }
    return buffer.toString().trimRight();
  }

  static CsvImportResult parseTransactions(
    String csvContent, {
    required String email,
  }) {
    final normalized = csvContent
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final rows = _parseCsvRows(normalized);

    final items = <Accounts>[];
    final warnings = <String>[];
    int skipped = 0;

    for (int i = 0; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.trim().isEmpty)) continue;

      // Skip header row if present
      if (i == 0 && _looksLikeHeader(row)) continue;

      if (row.length < 4) {
        skipped++;
        warnings.add('Row ${i + 1}: expected at least 4 columns');
        continue;
      }

      final rawDate = row[0].trim();
      final rawType = row[1].trim();
      final rawCategory = row[2].trim();
      final rawAmount = row[3].trim();
      final rawMemo = row.length >= 5 ? row[4].trim() : '';

      final parsedDate = DateTime.tryParse(rawDate);
      if (parsedDate == null) {
        skipped++;
        warnings.add('Row ${i + 1}: invalid date "$rawDate"');
        continue;
      }

      final cleanedAmount = rawAmount.replaceAll(RegExp(r'[^0-9.-]'), '');
      final parsedDouble = double.tryParse(cleanedAmount);
      if (parsedDouble == null || parsedDouble.round() <= 0) {
        skipped++;
        warnings.add('Row ${i + 1}: invalid amount "$rawAmount"');
        continue;
      }

      final datatype = parseType(rawType);
      final category = parseCategory(rawCategory, datatype: datatype);
      final formattedDate =
          '${parsedDate.year.toString().padLeft(4, '0')}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}';

      items.add(
        Accounts(
          datatype: datatype,
          email: email,
          date: formattedDate,
          category: category,
          amount: parsedDouble.round(),
          memo: rawMemo,
        ),
      );
    }

    return CsvImportResult(
      items: items,
      skippedRows: skipped,
      warnings: warnings,
    );
  }

  static bool _looksLikeHeader(List<String> row) {
    final first = row.first.trim().toLowerCase();
    return first == 'date' || first == 'day';
  }

  /// Maps a type name (`Income`, `Spending`, `Vault Save`, or 0-2) to its index.
  static int parseType(String raw) {
    final lower = raw.toLowerCase();
    final numeric = int.tryParse(lower);
    if (numeric != null && numeric >= 0 && numeric < typeData.length) {
      return numeric;
    }
    if (lower.contains('income')) return 0;
    if (lower.contains('vault') ||
        lower.contains('save') ||
        lower.contains('saving') ||
        lower.contains('asset')) {
      return 2;
    }
    return 1; // Default to Spending
  }

  /// Maps a category name (or its index) to its index in the category list
  /// for [datatype] (income has its own list). Unknown names map to 0.
  static int parseCategory(String raw, {int datatype = 1}) {
    final names = categoriesForType(datatype);
    final lower = raw.trim().toLowerCase();
    final numeric = int.tryParse(lower);
    if (numeric != null && numeric >= 0 && numeric < names.length) {
      return numeric;
    }
    for (int i = 0; i < names.length; i++) {
      if (names[i].toLowerCase() == lower) return i;
    }
    for (int i = 0; i < names.length; i++) {
      if (lower.isNotEmpty && names[i].toLowerCase().contains(lower)) {
        return i;
      }
    }
    return 0;
  }

  static String _escapeField(String field) {
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }

  static List<List<String>> _parseCsvRows(String input) {
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final currentField = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            currentField.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          currentField.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          currentRow.add(currentField.toString());
          currentField.clear();
        } else if (ch == '\n') {
          currentRow.add(currentField.toString());
          currentField.clear();
          rows.add(currentRow);
          currentRow = <String>[];
        } else {
          currentField.write(ch);
        }
      }
    }

    if (currentField.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentField.toString());
      rows.add(currentRow);
    }
    return rows;
  }
}
