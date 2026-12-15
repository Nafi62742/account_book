import 'package:account_book/res/gradient_colors.dart';
import 'package:flutter/material.dart';



class MyThemes {
  static final lightTheme = ThemeData(
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.colorPrime,
      ),
      primaryColor: AppColors.colorPrime,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.colorBtn,
      ),

      inputDecorationTheme: InputDecorationTheme(

        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(width: 1, color: AppColors.colorPrime),
          borderRadius: BorderRadius.circular(10.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: AppColors.colorPrime.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(10.0),

        ),
      ),
      textTheme:
      const TextTheme(
        headlineMedium: TextStyle(color: AppColors.colorTextW,
          fontSize: 24,
        ),
        headlineSmall: TextStyle(color: AppColors.colorTextW,
          fontSize: 16,
        ),
        bodyMedium:  TextStyle(color: AppColors.colorTextB,
            fontSize: 14
        ),bodyLarge:  TextStyle(color: AppColors.colorTextB,
            fontSize: 18
        ),//<-- SEE HERE
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(

              // padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
              //     const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0)),
              shape: MaterialStateProperty.all<OutlinedBorder>(
                  RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0))),
              backgroundColor:
                  MaterialStateProperty.all<Color>(Colors.transparent.withOpacity(0.0)),
              foregroundColor: MaterialStateProperty.all<Color>(AppColors.colorTextW))),
      // useMaterial3: true,


  );




  static final darkTheme = ThemeData(
    scaffoldBackgroundColor: Colors.grey,
    colorScheme: const ColorScheme.dark(),
    primaryColor: Colors.blueGrey,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.grey,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
            padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0)),
            shape: MaterialStateProperty.all<OutlinedBorder>(
                RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0))),
            backgroundColor: MaterialStateProperty.all<Color>(AppColors.blackAccent),
            foregroundColor: MaterialStateProperty.all<Color>(Colors.white))),
  );
}
