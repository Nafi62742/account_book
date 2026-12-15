import 'package:another_flushbar/flushbar.dart';
import 'package:another_flushbar/flushbar_route.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/core/constants/image_assets.dart';

class Utils {
  static double averageRating(List<int> rating) {
    var avgRating = 0;
    for (int i = 0; i < rating.length; i++) {
      avgRating = avgRating + rating[i];
    }
    return double.parse((avgRating / rating.length).toStringAsFixed(1));
  }

  static void fieldFocusChange(
    BuildContext context,
    FocusNode current,
    FocusNode nextFocus,
  ) {
    current.unfocus();
    FocusScope.of(context).requestFocus(nextFocus);
  }

  double mediaCalculation(BuildContext context, num value) {
    return MediaQuery.of(context).size.height * value;
  }

  static void toastMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: AppColors.snackBarGood,
      textColor: Colors.white,
    );
  }

  static void toastRedMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: AppColors.snackBarBad,
      textColor: Colors.white,
    );
  }

  static void flushBarErrorMessage(
    String message,
    IconData iconData,
    Color color,
    BuildContext context,
  ) {
    showFlushbar(
      context: context,
      flushbar: Flushbar(
        forwardAnimationCurve: Curves.decelerate,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        padding: const EdgeInsets.all(15),
        message: message,
        duration: const Duration(seconds: 3),
        borderRadius: BorderRadius.circular(8),
        flushbarPosition: FlushbarPosition.BOTTOM,
        backgroundColor: color,
        reverseAnimationCurve: Curves.easeInOut,
        positionOffset: 20,
        icon: Icon(iconData, size: 28, color: Colors.white),
      )..show(context),
    );
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> snackBar(
    String message,
    BuildContext context,
  ) {
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  static Future showLoading(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        // Prevent the dialog from being closed with the back gesture.
        return PopScope(
          canPop: false,
          child: const Dialog(
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.colorPrime),
            ),
          ),
        );
      },
    );
  }

  static void cancelLoading(BuildContext context) {
    Navigator.pop(context);
  }
}

Widget spaceHeight({required BuildContext context, required double size}) {
  return SizedBox(height: MediaQuery.of(context).size.height * size * 0.001);
}

Widget spaceWidth({required BuildContext context, required double size}) {
  return SizedBox(width: MediaQuery.of(context).size.width * size * 0.001);
}

Row textFieldHeading({required String text, required BuildContext context}) {
  TextTheme textThemes = Theme.of(context).textTheme;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(4.0),
        child: Text(text, style: textThemes.bodyMedium),
      ),
    ],
  );
}

Widget logoView({required BuildContext context, required double size}) {
  return Image.asset(
    ImageAssets.logo,
    height: MediaQuery.of(context).size.width * size,
    width: MediaQuery.of(context).size.width * size,
    fit: BoxFit.cover,
    //'assets/icons/logo.png',
  );
}

BoxDecoration buttonGradient() {
  return BoxDecoration(
    // color: AppColors.colorCard,
    gradient: LinearGradient(
      colors: containerColor,
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
    ),
    borderRadius: BorderRadius.circular(12.0),
  );
}

BoxDecoration gradientEffect() {
  return BoxDecoration(
    gradient: LinearGradient(
      colors: containerColor,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(10.0),
  );
}

Container customButton({
  required BuildContext context,
  required String text,
  required Function onTap,
  required double width,
  required double height,
}) {
  return Container(
    width: MediaQuery.of(context).size.width * width,
    height: MediaQuery.of(context).size.height * height,

    margin: const EdgeInsets.fromLTRB(0, 10, 0, 10),
    // decoration: BoxDecoration(borderRadius: BorderRadius.circular(90)),
    child: GestureDetector(
      onTap: () {
        onTap();
      }, // needed
      child: Stack(
        children: <Widget>[
          Image.asset(
            ImageAssets.button,
            width: MediaQuery.of(context).size.width * 1,
            fit: BoxFit.cover,
          ),
          Center(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.colorTextW,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
