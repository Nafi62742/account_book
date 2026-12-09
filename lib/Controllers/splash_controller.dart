import 'dart:async';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../res/gradient_colors.dart';
import '../routes/routes_name.dart';



class SplashController extends GetxController  {

  late AnimationController animationController;
  late Animation<double> animation;

  @override
  void onInit() {

    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void splashAnimation(BuildContext context, SingleTickerProviderStateMixin stp){

    animationController =
        AnimationController(
            vsync: stp, duration: const Duration(seconds: 2));
    animation = Tween<double>(begin: 0, end: 1).animate(animationController);
    animationController.forward();
    Timer(const Duration(seconds: 3), () {

      Navigator.pushReplacementNamed(context, RoutesName.widget_tree);
    });

  }

  void splashDispose(){
    animationController.dispose();
  }

}
splash(BuildContext context) {
  return SpinKitCircle(
    color: AppColors.colorPrime,
    size: MediaQuery.of(context).size.width*0.1,
  );
}
