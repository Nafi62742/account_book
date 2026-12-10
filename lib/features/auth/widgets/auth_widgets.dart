import 'package:flutter/material.dart';

import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';
import 'package:vault_quest/core/utils/utils.dart';


class AuthWidgets {

  Container LoginRegButton(BuildContext context, bool isLogin, Function onTap) {
    List<Color> colors = [
      Color(0xFF3D5FD4),
      Color(0xFF051D72),
    ];
    return Container(
      width: MediaQuery.of(context).size.width * .7,
      height: 50,

      margin: const EdgeInsets.fromLTRB(0, 10, 0, 10),
      child: GestureDetector(
        onTap: (){
          onTap();
        }, // needed
        child: Stack(

            children: <Widget>[

              Image.asset(ImageAssets.button,
                width: MediaQuery.of(context).size.width*1,
                fit: BoxFit.cover,
              ),
              Center(
                child: Text(
                  isLogin ? 'Log in' : 'Sign up',
                  style: const TextStyle(
                    color: AppColors.colorTextW,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              )
            ]
        ),
      ),
    );
  }
  Widget authBackground(BuildContext context, Widget widget) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImageAssets.backgroundSplash),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // LogoWidgets().logoImage(false, context),
              const Spacer(),
              whiteCard(context, widget),
            ],
          ),
        ),
      ),
    );
  }

  Widget whiteCard(BuildContext context, Widget widget) {
    return Container(
      width: Utils().mediaCalculation(context, 1.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(1.0),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.colorPrime,
            offset: Offset(0, 1), // changes the position of the shadow
            blurRadius: 3.0,
          ),
        ],
      ),
      padding: EdgeInsets.only(
          top: Utils().mediaCalculation(context, 0.04), left: 35, right: 35),
      child: widget,
    );
  }

  Widget signInText(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              fontFamily: 'Inter',
              fontStyle: FontStyle.normal),
        ),
      ],
    );
  }

  Widget authButton(BuildContext context,String title, VoidCallback onPress){
    return ElevatedButton(
      onPressed: onPress,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.colorBtn,
        foregroundColor: AppColors.colorTextW, // Text color
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), // Rounded corners
        ),
        minimumSize: Size(MediaQuery.of(context).size.width * 0.5,
            MediaQuery.of(context).size.height * 0.07),
      ),
      child: Text(title),
    );
  }

  Widget authTextField(
      String hintText,
      TextEditingController controller,
      TextInputType textInputType,
      FocusNode focusNode,
      bool isObscure,
      Function(String) onSubmitted) {
    return TextField(
      keyboardType: textInputType,
      focusNode: focusNode,
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        hintText: hintText,
      ),
      onSubmitted: onSubmitted,
    );
  }

}
