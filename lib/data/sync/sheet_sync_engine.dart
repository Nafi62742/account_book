import 'package:uuid/uuid.dart';
import 'package:vault_quest/core/constants/category_list.dart';
import 'package:vault_quest/core/services/csv_service.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';

/// Layout of the "Transactions" tab in the player's Google Sheet.
class SheetLayout {
  SheetLayout._();

  static const String tabName = 'Transactions';
  static const List<String> headers = [
    'ID',
    'Date',
    'Type',
    'Category',
    'Amount',
    'Memo',
    'Updated At',
  ];
  static const int columnCount = 7;

  /// Last column letter, for A1 ranges.
  static const String lastColumn = 'G';
}

/// Current time as UTC ISO-8601 with millisecond precision.
String syncTimestamp() => DateTime.fromMillisecondsSinceEpoch(
  DateTime.now().millisecondsSinceEpoch,
  isUtc: true,
).toIso8601String();

/// The outcome of merging the app's entries with the sheet's rows.
class SheetMergeResult {
  /// The player's transactions after the merge (deleted entries removed).
  final List<Accounts> local;

  /// Data rows the sheet should contain (no header row).
  final List<List<Object?>> sheetRows;

  /// Whether [sheetRows] differs from what the sheet holds now.
  final bool sheetNeedsWrite;

  /// Entries added or changed in the app because of sheet edits.
  final int pulled;

  /// App changes (new, edited or deleted entries) sent to the sheet.
  final int pushed;

  /// Entries removed from the app because their row was deleted in the sheet.
  final int removedLocally;

  /// Sheet rows that couldn't be read (bad date or amount). They are left in
  /// the sheet untouched so the player can fix them.
  final int unreadableRows;

  const SheetMergeResult({
    required this.local,
    required this.sheetRows,
    required this.sheetNeedsWrite,
    required this.pulled,
    required this.pushed,
    required this.removedLocally,
    required this.unreadableRows,
  });
}

class _ParsedRow {
  final String id;
  final String date;
  final int datatype;
  final int category;
  final int amount;
  final String memo;
  final String updatedAt;

  const _ParsedRow({
    required this.id,
    required this.date,
    required this.datatype,
    required this.category,
    required this.amount,
    required this.memo,
    required this.updatedAt,
  });

  String get fingerprint => SheetSyncEngine.fingerprint(
    date: date,
    datatype: datatype,
    category: category,
    amount: amount,
    memo: memo,
  );
}

/// Two-way merge between the app's entries and the sheet's rows.
///
/// The sheet is read in full on every sync, so no timestamps are needed for
/// edits made by hand:
/// - a row whose content differs from what was last synced was edited in the
///   sheet;
/// - a previously synced entry whose row is gone was deleted in the sheet;
/// - a row without an ID was typed in the sheet and gets one.
///
/// If the same entry changed in both places since the last sync, the app's
/// version wins.
class SheetSyncEngine {
  SheetSyncEngine._();

  static const Uuid _uuid = Uuid();

  static String fingerprint({
    required String date,
    required int datatype,
    required int category,
    required int amount,
    required String memo,
  }) => '$date|$datatype|$category|$amount|${memo.trim()}';

  static String fingerprintOf(Accounts a) => fingerprint(
    date: a.date ?? '',
    datatype: a.datatype ?? 1,
    category: a.category ?? 0,
    amount: a.amount ?? 0,
    memo: a.memo ?? '',
  );

  /// The sheet row for an app entry.
  static List<Object?> rowFor(Accounts a) => [
    a.syncId ?? '',
    a.date ?? '',
    typeData[(a.datatype ?? 1).clamp(0, typeData.length - 1)],
    categoryNameFor(a.datatype ?? 1, a.category),
    a.amount ?? 0,
    a.memo ?? '',
    a.updatedAt ?? '',
  ];

  static List<Object?> _pad(List<Object?> cells) => [
    for (var i = 0; i < SheetLayout.columnCount; i++)
      i < cells.length ? (cells[i] ?? '') : '',
  ];

  static bool _isBlank(List<Object?> cells) =>
      cells.every((c) => c == null || c.toString().trim().isEmpty);

  static String _text(Object? cell) => cell?.toString().trim() ?? '';

  /// Reads a Date cell: a `yyyy-MM-dd` text, or a date typed in the sheet,
  /// which the API returns as a serial number (days since 1899-12-30).
  static String? _parseDate(Object? cell) {
    if (cell is num) {
      final day = DateTime.utc(1899, 12, 30).add(Duration(days: cell.floor()));
      return VaultGameEngine.dayKey(day);
    }
    final parsed = DateTime.tryParse(_text(cell));
    return parsed == null ? null : VaultGameEngine.dayKey(parsed);
  }

  static int? _parseAmount(Object? cell) {
    if (cell is num) return cell.round();
    final cleaned = _text(cell).replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned)?.round();
  }

  /// Parses a data row, or returns null if it can't be read.
  static _ParsedRow? _parse(List<Object?> cells) {
    final date = _parseDate(cells[1]);
    final amount = _parseAmount(cells[4]);
    if (date == null || amount == null || amount <= 0) return null;
    final datatype = CsvService.parseType(_text(cells[2]));
    return _ParsedRow(
      id: _text(cells[0]),
      date: date,
      datatype: datatype,
      category: CsvService.parseCategory(_text(cells[3]), datatype: datatype),
      amount: amount,
      memo: _text(cells[5]),
      updatedAt: _text(cells[6]),
    );
  }

  static void _applyRow(Accounts target, _ParsedRow row) {
    target
      ..date = row.date
      ..datatype = row.datatype
      ..category = row.category
      ..amount = row.amount
      ..memo = row.memo;
  }

  static SheetMergeResult merge({
    required List<Accounts> local,
    required List<List<Object?>> sheetRows,
    required String email,
    String Function()? newId,
    String Function()? now,
  }) {
    final makeId = newId ?? () => _uuid.v4();
    final timestamp = (now ?? syncTimestamp)();

    final working = [for (final a in local) a.copy()];
    final bySyncId = <String, Accounts>{
      for (final a in working)
        if (a.syncId != null) a.syncId!: a,
    };

    final outRows = <List<Object?>>[];
    final result = <Accounts>[];
    final seen = <String>{};
    var sheetNeedsWrite = false;
    var pulled = 0;
    var pushed = 0;
    var removedLocally = 0;
    var unreadable = 0;

    Accounts markSynced(Accounts a) => a
      ..dirty = false
      ..syncedHash = fingerprintOf(a);

    for (final raw in sheetRows) {
      final cells = _pad(raw);
      if (_isBlank(cells)) {
        sheetNeedsWrite = true; // blank rows are dropped
        continue;
      }
      final row = _parse(cells);
      if (row == null) {
        unreadable++;
        outRows.add(cells); // keep it so the player can fix it
        continue;
      }

      // Typed in the sheet (no ID), or a copy-pasted row repeating an ID.
      if (row.id.isEmpty || seen.contains(row.id)) {
        final id = makeId();
        seen.add(id);
        final entry = Accounts(email: email, syncId: id, updatedAt: timestamp);
        _applyRow(entry, row);
        result.add(markSynced(entry));
        outRows.add([id, ...cells.sublist(1, 6), timestamp]);
        sheetNeedsWrite = true;
        pulled++;
        continue;
      }
      seen.add(row.id);

      final existing = bySyncId[row.id];
      if (existing == null) {
        // Added in the sheet with an ID, e.g. by another device.
        final entry = Accounts(
          email: email,
          syncId: row.id,
          updatedAt: row.updatedAt.isEmpty ? timestamp : row.updatedAt,
        );
        _applyRow(entry, row);
        result.add(markSynced(entry));
        outRows.add(cells);
        pulled++;
        continue;
      }

      if (existing.deleted) {
        // Deleted in the app: remove the row from the sheet.
        sheetNeedsWrite = true;
        pushed++;
        continue;
      }

      if (existing.dirty) {
        // Changed in the app: the app's version wins.
        final appRow = rowFor(existing);
        outRows.add(appRow);
        result.add(markSynced(existing));
        if (!_sameRow(appRow, cells)) sheetNeedsWrite = true;
        pushed++;
        continue;
      }

      if (row.fingerprint != existing.syncedHash) {
        // Edited in the sheet.
        _applyRow(existing, row);
        existing.updatedAt = timestamp;
        result.add(markSynced(existing));
        pulled++;
      } else {
        result.add(existing);
      }
      outRows.add(cells);
    }

    // App entries that have no row in the sheet.
    for (final entry in working) {
      if (entry.syncId != null && seen.contains(entry.syncId)) continue;
      if (entry.deleted) continue; // deleted in the app, nothing to remove
      if (entry.syncedHash != null && !entry.dirty) {
        // Synced before and its row is gone: deleted in the sheet.
        removedLocally++;
        continue;
      }
      entry.syncId ??= makeId();
      entry.updatedAt ??= timestamp;
      outRows.add(rowFor(entry));
      result.add(markSynced(entry));
      sheetNeedsWrite = true;
      pushed++;
    }

    return SheetMergeResult(
      local: result,
      sheetRows: outRows,
      sheetNeedsWrite: sheetNeedsWrite,
      pulled: pulled,
      pushed: pushed,
      removedLocally: removedLocally,
      unreadableRows: unreadable,
    );
  }

  static bool _sameRow(List<Object?> a, List<Object?> b) {
    for (var i = 0; i < SheetLayout.columnCount; i++) {
      if ((a[i] ?? '').toString() != (b[i] ?? '').toString()) return false;
    }
    return true;
  }
}
