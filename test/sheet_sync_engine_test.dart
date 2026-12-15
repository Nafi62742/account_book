import 'package:flutter_test/flutter_test.dart';
import 'package:vault_quest/core/constants/category_list.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/sync/sheet_sync_engine.dart';

const email = 'a@x.com';

Accounts entry(
  String syncId, {
  int amount = 100,
  String memo = 'lunch',
  bool dirty = false,
  bool synced = true,
  bool deleted = false,
}) {
  final a = Accounts(
    id: syncId.hashCode,
    email: email,
    date: '2026-12-10',
    datatype: 1,
    category: 0,
    amount: amount,
    memo: memo,
    syncId: syncId,
    updatedAt: '2026-12-10T00:00:00.000Z',
  );
  if (synced) a.syncedHash = SheetSyncEngine.fingerprintOf(a);
  a
    ..dirty = dirty
    ..deleted = deleted;
  return a;
}

List<Object?> row(String id, {int amount = 100, String memo = 'lunch'}) => [
  id,
  '2026-12-10',
  'Spending',
  'Food',
  amount,
  memo,
  '',
];

SheetMergeResult merge(List<Accounts> local, List<List<Object?>> sheet) {
  var n = 0;
  return SheetSyncEngine.merge(
    local: local,
    sheetRows: sheet,
    email: email,
    newId: () => 'new-${++n}',
    now: () => 'NOW',
  );
}

void main() {
  test('first sync uploads every app entry to an empty sheet', () {
    final r = merge([
      entry('a', dirty: true, synced: false),
      entry('b', dirty: true, synced: false),
    ], []);
    expect(r.sheetNeedsWrite, isTrue);
    expect(r.pushed, 2);
    expect(r.sheetRows.map((x) => x[0]), ['a', 'b']);
    expect(r.local.every((a) => !a.dirty && a.syncedHash != null), isTrue);
  });

  test('nothing changed: no write', () {
    final r = merge([entry('a')], [row('a')]);
    expect(r.sheetNeedsWrite, isFalse);
    expect([r.pulled, r.pushed, r.removedLocally], [0, 0, 0]);
  });

  test('row typed in the sheet is imported and given an ID', () {
    final r = merge([], [
      ['', '2026-12-11', 'income', 'food', 5000, 'salary'],
    ]);
    expect(r.pulled, 1);
    expect(r.sheetNeedsWrite, isTrue);
    expect(r.sheetRows.single[0], 'new-1');
    final a = r.local.single;
    expect(a.syncId, 'new-1');
    expect(a.datatype, 0);
    expect(a.amount, 5000);
    expect(a.date, '2026-12-11');
  });

  test('a date typed as a real date (serial number) is understood', () {
    // 46366 = 2026-12-10 as a Sheets serial date.
    final r = merge([], [
      ['x', 46366, 'Spending', 'Food', 300, ''],
    ]);
    expect(r.local.single.date, '2026-12-10');
  });

  test('edit made in the sheet updates the app', () {
    final r = merge([entry('a')], [row('a', amount: 999)]);
    expect(r.pulled, 1);
    expect(r.local.single.amount, 999);
    expect(r.sheetNeedsWrite, isFalse);
  });

  test('formatting-only differences are not treated as edits', () {
    final r = merge(
      [entry('a')],
      [
        ['a', '2026-12-10', 'spending', 'FOOD', 100.0, ' lunch '],
      ],
    );
    expect(r.pulled, 0);
  });

  test('when both sides changed, the app wins', () {
    final r = merge(
      [entry('a', amount: 500, dirty: true)],
      [row('a', amount: 999)],
    );
    expect(r.pushed, 1);
    expect(r.local.single.amount, 500);
    expect(r.sheetRows.single[4], 500);
    expect(r.sheetNeedsWrite, isTrue);
  });

  test('row deleted in the sheet removes the entry from the app', () {
    final r = merge([entry('a'), entry('b')], [row('a')]);
    expect(r.removedLocally, 1);
    expect(r.local.map((a) => a.syncId), ['a']);
  });

  test('entry deleted in the app removes its row from the sheet', () {
    final r = merge(
      [entry('a', deleted: true, dirty: true), entry('b')],
      [row('a'), row('b')],
    );
    expect(r.sheetRows.map((x) => x[0]), ['b']);
    expect(r.local.map((a) => a.syncId), ['b']);
    expect(r.sheetNeedsWrite, isTrue);
  });

  test('unreadable rows stay in the sheet and are not imported', () {
    final r = merge([], [
      ['', '14/12/2026', 'Spending', 'Food', 100, ''],
      ['', '2026-12-14', 'Spending', 'Food', 'abc', ''],
    ]);
    expect(r.unreadableRows, 2);
    expect(r.local, isEmpty);
    expect(r.sheetRows, hasLength(2));
  });

  test('a copy-pasted row repeating an ID becomes its own entry', () {
    final r = merge([entry('a')], [row('a'), row('a', amount: 7)]);
    expect(r.local, hasLength(2));
    expect(r.sheetRows[1][0], 'new-1');
    expect(r.local.last.amount, 7);
  });

  test('income rows use the income categories both ways', () {
    final income = Accounts(
      id: 1,
      email: email,
      date: '2026-12-10',
      datatype: 0,
      category: 0,
      amount: 50000,
      memo: 'Payday',
      syncId: 'inc',
      updatedAt: 'T',
    )..dirty = true;
    final up = merge([income], []);
    expect(up.sheetRows.single[2], 'Income');
    expect(up.sheetRows.single[3], 'Salary');

    final down = merge([], [
      ['', '2026-12-11', 'Income', 'Gift', 2000, 'Birthday', ''],
    ]);
    final pulled = down.local.single;
    expect(pulled.datatype, 0);
    expect(pulled.category, incomeCategoryData.indexOf('Gift'));
  });

  test('blank rows are dropped', () {
    final r = merge(
      [entry('a')],
      [
        ['', '', '', '', '', ''],
        row('a'),
      ],
    );
    expect(r.sheetRows, hasLength(1));
    expect(r.sheetNeedsWrite, isTrue);
  });

  test('merge does not modify the input entries', () {
    final local = [entry('a', dirty: true, synced: false)];
    merge(local, []);
    expect(local.single.dirty, isTrue);
    expect(local.single.syncedHash, isNull);
  });
}
