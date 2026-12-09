import 'package:flutter/material.dart';

import '../../res/gradient_colors.dart';
import '../../res/image_assets.dart';

Widget splashView({required BuildContext context, required double size}) {
  return CircleAvatar(
    backgroundImage: const AssetImage(ImageAssets.backgroundSplash),
    radius:  MediaQuery.of(context).size.width * size*0.35,
    backgroundColor: AppColors.colorCard,
  );
}