import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:account_book/Model/user_model.dart';
import 'package:get/get.dart';

import '../res/gradient_colors.dart';



class UserRepo extends GetxController{
  static UserRepo get instances => Get.find();

  final _db = FirebaseFirestore.instance;

  createUser(UserModel user) async {
    await _db.collection('users').add(user.toJS())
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
  Future<void>updateUser(UserModel user) async {
    await _db.collection('users').doc(user.id).update(user.toJS());
  }

  Future<UserModel> getUserDetails(String email) async {
    final snapshot = await _db.collection('users').where('email', isEqualTo: email).get();
    final userData = snapshot.docs.map((e) => UserModel.fromSnapshot(e)).single;
    return userData;
  }
  Future<List<UserModel>> allUserInfo() async {
    final snapshot = await _db.collection('users').get();
    final userData = snapshot.docs.map((e) => UserModel.fromSnapshot(e)).toList();
    return userData;
  }
}