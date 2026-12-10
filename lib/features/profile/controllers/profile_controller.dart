import 'package:get/get.dart';
import 'package:vault_quest/features/auth/controllers/user_controller.dart';
import 'package:vault_quest/data/models/user_model.dart';
import 'package:vault_quest/data/repositories/user_repository.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';

class ProfileController extends GetxController {
  static ProfileController get instance => Get.find();
  final UserController userController = Get.put(UserController());
  final UserRepo _userRepo = Get.put(UserRepo());

  Future<UserModel?> getuserData() async {
    final email = Auth().currentUser?.email;
    if (email != null) {
      userController.userEmail = email;
      return _userRepo.getUserDetails(email);
    }
    return null;
  }

  Future<List<UserModel>> getAllUser() async => _userRepo.allUserInfo();

  Future<void> updateRecord(UserModel user) async {
    await _userRepo.updateUser(user);
  }
}
