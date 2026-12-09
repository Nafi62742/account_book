import 'package:get/get.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/data/local/local_database.dart';

class AccountRepo extends GetxController {
  static AccountRepo get instances => Get.find();

  Future<Accounts> addTransaction(Accounts account) async {
    return LocalDatabase.instance.addTransaction(account);
  }

  Future<void> updateTransaction(Accounts account) async {
    await LocalDatabase.instance.updateTransaction(account);
  }

  Future<void> deleteTransaction(int id) async {
    await LocalDatabase.instance.deleteTransaction(id);
  }

  Future<List<Accounts>> getTransactionsForUser(String? email) async {
    return LocalDatabase.instance.getTransactions(email: email);
  }
}
