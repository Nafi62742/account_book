// import 'package:account_book/ReuseableWidget/reusuable_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
//
// import '../Controllers/splash_controller.dart';
// import '../res/gradient_colors.dart';
//
//
// class Loading extends StatefulWidget {
//   const Loading({Key? key}) : super(key: key);
//
//   @override
//   _LoadingState createState() => _LoadingState();
// }
//
// class _LoadingState extends State<Loading> with SingleTickerProviderStateMixin{
//
//   SplashController splashController = Get.put(SplashController());
//
//   @override
//   void initState() {
//     super.initState();
//     splashController.splashAnimation(context , this);
//
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     FocusScope.of(context).unfocus();
//     return Scaffold(
//       appBar: AppBar(
//         toolbarHeight: MediaQuery.of(context).size.height*0.002,
//         backgroundColor: AppColors.appbarLight,
//         elevation: 0.0,
//       ),
//       body: Center(
//         child: Column(
//           // mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             Stack(
//               clipBehavior: Clip.none,
//               children: <Widget>[
//                 AnimatedContainer(
//                   duration: Duration(seconds: 1),
//                   height: MediaQuery.of(context).size.height * 0.46,
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                       borderRadius: const BorderRadius.only(
//                         bottomLeft: Radius.circular(115.0),
//                         bottomRight: Radius.circular(115.0),
//                       ),
//                       gradient: LinearGradient(
//                         colors: colors,
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                       )),
//                 ),
//                 Positioned(
//                   child: FadeTransition(
//                     opacity: splashController.animation,
//                       child: splashView(context: context, size: 0.45)
//                   ),
//                   bottom: -75,
//
//                   left: MediaQuery.of(context).size.width*0.35,
//                 )
//               ],
//             ),
//             // logoView(context: context, size: 0.5),
//
//             spaceHeight(context: context, size: 100),
//             FadeTransition(
//               opacity: splashController.animation,
//               child: const Text(
//                 "Account Book",
//                 style: TextStyle(
//                   fontSize: 40,
//                 ),
//               ),
//             ),
//             spaceHeight(context: context, size: 20),
//             const Text(
//               "Here you can keep track of everything",
//               style: TextStyle(
//                 fontSize: 20,
//               ),
//             ),
//             spaceHeight(context: context, size: 20),
//             splash(context),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // splash() {
// //   return const SpinKitCircle(
// //     color: color_prime,
// //     size: 50.0,
// //   );
// // }
