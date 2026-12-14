import 'package:flutter/material.dart';

import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';
import 'package:vault_quest/app/routes/routes_name.dart';



Container loginRegButton(BuildContext context, bool isLogin, Function onTap) {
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


Row signUpOption(bool noAccount,BuildContext context){
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      Text(noAccount? "Don't have an account?" :"Do you have an account",
        style: const TextStyle(
          color: AppColors.colorTextB,
          fontSize: 16,
        ),
      ),
      GestureDetector(
        onTap:(){
          noAccount?Navigator.pushNamed(context, RoutesName.registration)
          :Navigator.pop(context)          ;
        },
        child: Text(noAccount?'Sign Up':'Login',
          style: const TextStyle(
            decoration: TextDecoration.underline,
            color: AppColors.colorTextB,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),

    ],
  );
}