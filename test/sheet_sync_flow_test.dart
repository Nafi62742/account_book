import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/sync/google_sheets_gateway.dart';
import 'package:vault_quest/data/sync/sheet_sync_service.dart';

/// In-memory stand-in for the Google Sheet.
class FakeSheet implements SheetGateway {
  final List<List<Object?>> rows = [];
  void Function()? duringRead;
  int writes = 0;

  @override
  Future<List<List<Object?>>> readRows() async {
    final copy = [for (final r in rows) List<Object?>.of(r)];
    duringRead?.call();
    return copy;
  }

  @override
  Future<void> writeRows(
    List<List<Object?>> newRows, {
    required int previousRowCount,
  }) async {
    writes++;
    rows
      ..clear()
      ..addAll([for (final r in newRows) List<Object?>.of(r)]);
  }
}

const player = 'p@x.com';

Future<LocalDatabase> device({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final db = LocalDatabase.instance..debugReset();
  await db.init();
  return db;
}

Future<void> sync(FakeSheet sheet) =>
    SheetSyncService.syncWithGateway(sheet, player);

Accounts spend(int amount, [String memo = '']) => Accounts(
  datatype: 1,
  category: 0,
  date: '2026-12-10',
  amount: amount,
  memo: memo,
);

void main() {
  late FakeSheet sheet;
  setUp(() => sheet = FakeSheet());

  Future<LocalDatabase> linkedPlayer() async {
    final db = await device();
    await db.register(email: player, password: 'pass123');
    await db.linkGoogleSheet(sheetId: 'sheet-1', accountEmail: 'g@gmail.com');
    return db;
  }

  test('app entries go to the sheet; sheet edits come back', () async {
    final db = await linkedPlayer();
    await db.addTransaction(spend(450, 'coffee'));
    await sync(sheet);
    expect(sheet.rows.single[4], 450);
    expect(sheet.rows.single[0], isNotEmpty);
    expect(db.sheetLastSyncedAt, isNotNull);

    // Edit the amount in the sheet and add a row by hand.
    sheet.rows.single[4] = 500;
    sheet.rows.add(['', '2026-12-11', 'Income', 'Food', 3000, 'gift']);
    await sync(sheet);

    final mine = await db.getTransactions(email: player);
    expect(mine.map((t) => t.amount).toSet(), {500, 3000});
    expect(sheet.rows[1][0], isNotEmpty, reason: 'typed row got an ID');
  });

  test('deletes travel both ways', () async {
    final db = await linkedPlayer();
    await db.addTransaction(spend(1));
    await db.addTransaction(spend(2));
    await sync(sheet);

    // Delete in the app: hidden immediately, row removed on sync.
    final first = (await db.getTransactions(email: player)).first;
    await db.deleteTransaction(first.id!);
    expect(await db.getTransactions(email: player), hasLength(1));
    await sync(sheet);
    expect(sheet.rows, hasLength(1));

    // Delete the remaining row in the sheet.
    sheet.rows.clear();
    await sync(sheet);
    expect(await db.getTransactions(email: player), isEmpty);
    expect(db.transactionsForSync(), isEmpty, reason: 'no hidden leftovers');
  });

  test('a second device linked to the same sheet gets the entries', () async {
    final a = await linkedPlayer();
    await a.addTransaction(spend(111));
    await sync(sheet);

    final b = await linkedPlayer(); // fresh device, same player
    await sync(sheet);
    final onB = await b.getTransactions(email: player);
    expect(onB.map((t) => t.amount), contains(111));
    // Nothing was duplicated in the sheet.
    final ids = sheet.rows.map((r) => r[0]).toList();
    expect(ids.toSet().length, ids.length);
  });

  test(
    'changes made while a sync is running are kept for the next one',
    () async {
      final db = await linkedPlayer();
      await db.addTransaction(spend(10));
      sheet.duringRead = () {
        sheet.duringRead = null;
        db.addTransaction(spend(20, 'added mid-sync'));
      };
      await sync(sheet);
      await Future<void>.delayed(Duration.zero);

      final mine = await db.getTransactions(email: player);
      expect(mine.map((t) => t.amount).toSet(), {10, 20});
      final mid = mine.firstWhere((t) => t.amount == 20);
      expect(mid.dirty, isTrue);

      await sync(sheet);
      expect(sheet.rows.map((r) => r[4]).toSet(), {10, 20});
    },
  );

  test(
    'without a linked sheet nothing changes in how the app stores data',
    () async {
      final db = await device();
      await db.register(email: player, password: 'pass123');
      final t = await db.addTransaction(spend(5));
      await db.deleteTransaction(t.id!);
      expect(db.transactionsForSync(), isEmpty, reason: 'erased, not hidden');
    },
  );

  test('editing keeps the sync ID and marks the entry for upload', () async {
    final db = await linkedPlayer();
    final t = await db.addTransaction(spend(5));
    await sync(sheet);
    final syncId = t.syncId;

    await db.updateTransaction(Accounts(id: t.id, amount: 6, date: t.date));
    final edited = (await db.getTransactions(email: player)).single;
    expect(edited.syncId, syncId);
    expect(edited.dirty, isTrue);
    expect(edited.amount, 6);
  });

  test('entries saved before sync existed get sync IDs on load', () async {
    final db = await device(
      prefs: {
        'vq_seeded_v1': true,
        'vq_users': json.encode([]),
        'vq_transactions': json.encode([
          {
            'id': 1,
            'dataType': 1,
            'email': player,
            'date': '2026-12-01',
            'Category': 0,
            'amount': 5,
            'memo': '',
          },
        ]),
      },
    );
    final all = await db.getTransactions();
    expect(all.single.syncId, isNotEmpty);
  });

  test('unlinking drops hidden deletes and stops upload tracking', () async {
    final db = await linkedPlayer();
    final t = await db.addTransaction(spend(5));
    await sync(sheet);
    await db.deleteTransaction(t.id!);
    await db.unlinkGoogleSheet();
    expect(db.googleSheetId, isNull);
    expect(db.transactionsForSync(), isEmpty);
  });

  test('sheet URL helper', () {
    expect(
      GoogleSheetsGateway.spreadsheetUrl('abc'),
      'https://docs.google.com/spreadsheets/d/abc',
    );
  });
}
