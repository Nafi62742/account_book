import 'package:flutter_test/flutter_test.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/features/transactions/screens/search_entries_screen.dart';

List<String> words(String q) => q.toLowerCase().split(' ');

void main() {
  final lunch = Accounts(
    datatype: 1,
    category: 0,
    amount: 450,
    memo: 'Lunch with Rafi',
    date: '2026-12-10',
  );
  final salary = Accounts(
    datatype: 0,
    category: 0,
    amount: 50000,
    memo: '',
    date: '2026-11-30',
  );

  test('matches memo, category, type, amount and month', () {
    expect(entryMatchesSearch(lunch, words('rafi')), isTrue);
    expect(entryMatchesSearch(lunch, words('food')), isTrue);
    expect(entryMatchesSearch(lunch, words('spending 450')), isTrue);
    expect(entryMatchesSearch(lunch, words('december')), isTrue);
    expect(entryMatchesSearch(salary, words('salary november')), isTrue);
    expect(entryMatchesSearch(salary, words('income')), isTrue);
  });

  test('every word must match', () {
    expect(entryMatchesSearch(lunch, words('lunch salary')), isFalse);
    expect(entryMatchesSearch(salary, words('food')), isFalse);
    expect(entryMatchesSearch(lunch, const []), isTrue);
  });
}
