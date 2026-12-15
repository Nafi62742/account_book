
import 'package:account_book/routes/routes_name.dart';
import 'package:account_book/widget_tree.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../utils/Components/appBase.dart';
import '../view/auth_view/add_data.dart';
import '../view/auth_view/login.dart';
import '../view/auth_view/registration_screen.dart';
import '../view/innitial_view/splash_screen.dart';
import '../view/user_view/details.dart';
import '../view/user_view/details_chart.dart';
import '../view/user_view/home_screen.dart';
import '../view/user_view/my_profile.dart';


class Routes {

  static Route<dynamic>  generateRoute(RouteSettings settings){

    switch(settings.name){
      case RoutesName.splash:
        return MaterialPageRoute(builder: (BuildContext context) =>  const Loading());

      case RoutesName.home:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const HomePage());

      case RoutesName.beacon:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const MyProfile());

      case RoutesName.widget_tree:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const WidgetTree());

      case RoutesName.add_data:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const Add_data());

      case RoutesName.pie_chart:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const DetailsChart());

      case RoutesName.details_page:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const MoreDetails());

      case RoutesName.footer:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const Footer());

      case RoutesName.registration:
        return PageTransition(type: PageTransitionType.bottomToTop, child: const Reg());




      case RoutesName.login:
        return CupertinoPageRoute(builder: (_) => const Login());

    // '/':(context)=>const Loading(),**
    // '/widget':(context)=>const WidgetTree(),**
    // // '/':(context)=>const WidgetTree(),**
    // '/login':(context)=> Login(),**
    // '/home':(context)=>const HomePage(),**
    // '/my_profile':(context)=>const MyProfile(),**
    // '/my_data':(context)=>const Add_data(),**
    // '/pie':(context)=>const Details_Chart(),**
    // '/details':(context)=>const MoreDetails(),**
    // '/footer':(context)=>const Footer(),**
    //
    // '/reg':(context)=>const Reg(),**



      default:
        return MaterialPageRoute(builder: (_){
          return const Scaffold(
            body: Center(
              child: Text('No route defined'),
            ),
          );
        });

    }
  }
}