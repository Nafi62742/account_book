import 'package:flutter/material.dart';

import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';

Container CustomGridButton({
  required BuildContext context,
  required String text,
  required Function onTap,
  required double width,
  required double height})
{
  return Container(
    width: MediaQuery.of(context).size.width * width,
    height: MediaQuery.of(context).size.height * height,
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.0)
    ),
    margin: const EdgeInsets.fromLTRB(0, 10, 0, 10),
    // decoration: BoxDecoration(borderRadius: BorderRadius.circular(90)),
    child: GestureDetector(
      onTap: (){
        onTap();
      }, // needed
      child: Stack(

          children: <Widget>[

            Image.asset(ImageAssets.gridButton,
              width: MediaQuery.of(context).size.width*.8,
              fit: BoxFit.cover,
            ),
            Center(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.colorTextB,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            )
          ]
      ),
    ),
  );
}
