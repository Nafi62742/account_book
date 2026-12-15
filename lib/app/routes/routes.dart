import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/app/widget_tree.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import 'package:vault_quest/app/navigation/app_shell.dart';
import 'package:vault_quest/features/transactions/screens/add_transaction_screen.dart';
import 'package:vault_quest/features/auth/screens/login_screen.dart';
import 'package:vault_quest/features/auth/screens/registration_screen.dart';
import 'package:vault_quest/features/splash/screens/splash_screen.dart';
import 'package:vault_quest/features/transactions/screens/transaction_details_screen.dart';
import 'package:vault_quest/features/analytics/screens/details_chart.dart';
import 'package:vault_quest/features/home/screens/home_screen.dart';
import 'package:vault_quest/features/profile/screens/my_profile.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutesName.splash:
        return MaterialPageRoute(
          builder: (BuildContext context) => const Loading(),
        );

      case RoutesName.home:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const HomePage(),
        );

      case RoutesName.beacon:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const MyProfile(),
        );

      case RoutesName.widgetTree:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const WidgetTree(),
        );

      case RoutesName.addData:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const AddTransactionScreen(),
        );

      case RoutesName.pieChart:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const DetailsChart(),
        );

      case RoutesName.detailsPage:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const MoreDetails(),
        );

      case RoutesName.footer:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const Footer(),
        );

      case RoutesName.registration:
        return PageTransition(
          type: PageTransitionType.bottomToTop,
          child: const Reg(),
        );

      case RoutesName.login:
        return CupertinoPageRoute(builder: (_) => const Login());

      // '/':(context)=>const Loading(),**
      // '/widget':(context)=>const WidgetTree(),**
      // // '/':(context)=>const WidgetTree(),**
      // '/login':(context)=> Login(),**
      // '/home':(context)=>const HomePage(),**
      // '/my_profile':(context)=>const MyProfile(),**
      // '/my_data':(context)=>const AddTransactionScreen(),**
      // '/pie':(context)=>const Details_Chart(),**
      // '/details':(context)=>const MoreDetails(),**
      // '/footer':(context)=>const Footer(),**
      //
      // '/reg':(context)=>const Reg(),**

      default:
        return MaterialPageRoute(
          builder: (_) {
            return const Scaffold(
              body: Center(child: Text('No route defined')),
            );
          },
        );
    }
  }
}
