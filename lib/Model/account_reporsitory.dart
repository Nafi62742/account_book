import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../res/gradient_colors.dart';
import 'account_model.dart';


class AccountRepo extends GetxController{
  static AccountRepo get instances => Get.find();

  final _db = FirebaseFirestore.instance;

  createUser(AccountModel user) async {
    await _db.collection('accounts').add(user.toJS())
        .whenComplete(() => Get.snackbar('Success', 'Your account has been created!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.snackBarGood,
      colorText: Colors.white,
    )
    )
        .catchError((error,stacktrace){

      Get.snackbar('Failed', 'Something wrong',

        snackPosition: SnackPosition.BOTTOM,

        backgroundColor: AppColors.snackBarBad.withOpacity(0.1),
        colorText: Colors.white,
      );
    })
    ;
  }
  Future<void>updateUser(AccountModel user) async {
    await _db.collection('accounts').doc(user.id).update(user.toJS());
  }

  Future<AccountModel> getUserDetails(String email) async {
    final snapshot = await _db.collection('accounts').where('email', isEqualTo: email).get();
    final userData = snapshot.docs.map((e) => AccountModel.fromSnapshot(e)).single;
    return userData;
  }
  Future<List<AccountModel>> allUserInfo() async {
    final snapshot = await _db.collection('accounts').get();
    final userData = snapshot.docs.map((e) => AccountModel.fromSnapshot(e)).toList();
    return userData;
  }
}