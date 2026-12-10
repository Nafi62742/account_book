import 'package:get/get.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/data/local/local_database.dart';

class UserRepo extends GetxController {
  static UserRepo get instances => Get.find();

  Future<void> createUser(UserModel user) async {
    await LocalDatabase.instance.upsertUser(user);
  }

  Future<void> updateUser(UserModel user) async {
    await LocalDatabase.instance.upsertUser(user);
  }

  Future<UserModel?> getUserDetails(String email) async {
    return LocalDatabase.instance.getUserByEmail(email);
  }

  Future<List<UserModel>> allUserInfo() async {
    return LocalDatabase.instance.getAllUsers();
  }
}
