import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/local/password_hasher.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/models/user_model.dart';

Future<LocalDatabase> freshDb([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final db = LocalDatabase.instance..debugReset();
  await db.init();
  return db;
}

void main() {
  group('PasswordHasher', () {
    test('verifies the right password only', () {
      final salt = PasswordHasher.newSalt();
      final hash = PasswordHasher.hash('secret1', salt);
      expect(PasswordHasher.verify('secret1', salt, hash), isTrue);
      expect(PasswordHasher.verify('secret2', salt, hash), isFalse);
      expect(
        PasswordHasher.hash('secret1', PasswordHasher.newSalt()),
        isNot(hash),
      );
    });
  });

  group('LocalDatabase', () {
    test('never stores plain-text passwords', () async {
      final db = await freshDb();
      await db.register(email: 'a@x.com', password: 'hunter22');
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('vq_users')!;
      expect(raw.contains('hunter22'), isFalse);
      expect(raw.contains('"password"'), isFalse);

      await db.signOut();
      await expectLater(db.signIn('a@x.com', 'wrong'), throwsException);
      final user = await db.signIn('a@x.com', 'hunter22');
      expect(user.email, 'a@x.com');
    });

    test('budget, currency and quests are per player', () async {
      final db = await freshDb();
      await db.register(email: 'a@x.com', password: 'pass123');
      await db.setDailyBudget(1000);
      await db.setCurrencySymbol('\$');
      await db.claimQuest('2026-12-10:log_today');

      await db.register(email: 'b@x.com', password: 'pass123');
      expect(db.dailyBudget, 3000);
      expect(db.currencySymbol, '৳');
      expect(db.claimedQuests, isEmpty);

      await db.signIn('a@x.com', 'pass123');
      expect(db.dailyBudget, 1000);
      expect(db.currencySymbol, '\$');
      expect(db.claimedQuests, contains('2026-12-10:log_today'));
    });

    test('budget change only applies from today', () async {
      final db = await freshDb();
      await db.register(email: 'a@x.com', password: 'pass123');
      await db.setDailyBudget(1200);
      final today = DateTime.now();
      final schedule = db.budgetSchedule;
      expect(schedule.budgetOn(today), 1200);
      expect(schedule.budgetOn(today.subtract(const Duration(days: 1))), 3000);
    });

    test(
      'migrates legacy plain-text passwords and device-wide settings',
      () async {
        final db = await freshDb({
          'vq_seeded_v1': true,
          'vq_users': json.encode([
            {
              'id': 'u1',
              'name': 'Old',
              'email': 'old@x.com',
              'dob': '',
              'password': 'oldpass',
            },
            {
              'id': 'u2',
              'name': 'Other',
              'email': 'other@x.com',
              'dob': '',
              'password': 'otherpass',
            },
          ]),
          'vq_transactions': json.encode([]),
          'vq_current_user_email': 'old@x.com',
          'vq_daily_budget': 2000.0,
          'vq_currency_symbol': '€',
          'vq_claimed_quests': ['2026-12-01:log_today'],
        });

        expect(db.dailyBudget, 2000);
        expect(db.currencySymbol, '€');
        expect(db.claimedQuests, {'2026-12-01:log_today'});

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('vq_users')!.contains('oldpass'), isFalse);
        expect(prefs.containsKey('vq_daily_budget'), isFalse);
        expect(prefs.containsKey('vq_claimed_quests'), isFalse);

        await db.signOut();
        await db.signIn('other@x.com', 'otherpass');
        expect(db.currencySymbol, '€');
        expect(db.claimedQuests, isEmpty);

        // Survives a restart.
        db.debugReset();
        await db.init();
        expect(db.currentUser?.email, 'other@x.com');
        await db.signOut();
        await db.signIn('old@x.com', 'oldpass');
        expect(db.dailyBudget, 2000);
      },
    );

    test('changing email moves transactions and settings', () async {
      final db = await freshDb();
      await db.register(email: 'a@x.com', password: 'pass123');
      await db.setDailyBudget(900);
      await db.addTransaction(
        Accounts(
          datatype: 1,
          amount: 100,
          date: VaultGameEngine.dayKey(DateTime.now()),
        ),
      );
      final id = db.currentUser!.id;

      await db.upsertUser(UserModel(id: id, email: 'new@x.com'));

      expect(db.currentUser?.email, 'new@x.com');
      expect(await db.getTransactions(email: 'new@x.com'), hasLength(1));
      expect(await db.getTransactions(email: 'a@x.com'), isEmpty);
      expect(db.dailyBudget, 900);
    });

    test('cannot change email to one already in use', () async {
      final db = await freshDb();
      await db.register(email: 'a@x.com', password: 'pass123');
      final id = db.currentUser!.id;
      await expectLater(
        db.upsertUser(UserModel(id: id, email: LocalDatabase.defaultDemoEmail)),
        throwsException,
      );
    });
  });
}
