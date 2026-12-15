import 'package:flutter/material.dart';

import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';

Widget splashView({required BuildContext context, required double size}) {
  return CircleAvatar(
    backgroundImage: const AssetImage(ImageAssets.backgroundSplash),
    radius: MediaQuery.of(context).size.width * size * 0.35,
    backgroundColor: AppColors.colorCard,
  );
}
