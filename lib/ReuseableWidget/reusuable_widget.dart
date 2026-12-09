//
// import 'package:flutter/material.dart';
// import 'package:pie_chart/pie_chart.dart';
//
// import '../main.dart';
// import '../res/catagory_list.dart';
// import '../res/gradient_colors.dart';
// import '../res/image_assets.dart';
//
//
// BoxDecoration GradientEffect() {
//   return BoxDecoration(
//     gradient: LinearGradient(
//       colors: container_color,
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     ),
//     borderRadius: BorderRadius.circular(10.0),
//   );
// }
// BoxDecoration ButtonGradient() {
//   return BoxDecoration(
//     gradient: LinearGradient(
//       colors: container_color,
//       begin: Alignment.bottomCenter,
//       end: Alignment.topCenter,
//     ),
//     borderRadius: BorderRadius.circular(12.0),
//   );
// }
//
//
// Container CustomButton({
//   required BuildContext context,
//   required String text,
//   required Function onTap,
//   required double width,
//   required double height})
// {
//   return Container(
//     width: MediaQuery.of(context).size.width * width,
//     height: MediaQuery.of(context).size.height * height,
//
//     margin: const EdgeInsets.fromLTRB(0, 10, 0, 10),
//     // decoration: BoxDecoration(borderRadius: BorderRadius.circular(90)),
//     child: GestureDetector(
//     onTap: (){
//       onTap();
//     }, // needed
//         child: Stack(
//
//           children: <Widget>[
//
//             Image.asset(ImageAssets.button,
//               width: MediaQuery.of(context).size.width*1,
//               fit: BoxFit.cover,
//             ),
//             Center(
//               child: Text(
//                 text,
//                 style: const TextStyle(
//                   color: AppColors.color_textw,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                 ),
//               ),
//             )
//           ]
//         ),
//     ),
//   );
// }
// Container CustomGridButton({
//   required BuildContext context,
//   required String text,
//   required Function onTap,
//   required double width,
//   required double height})
// {
//   return Container(
//     width: MediaQuery.of(context).size.width * width,
//     height: MediaQuery.of(context).size.height * height,
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(20.0)
//     ),
//     margin: const EdgeInsets.fromLTRB(0, 10, 0, 10),
//     // decoration: BoxDecoration(borderRadius: BorderRadius.circular(90)),
//     child: GestureDetector(
//     onTap: (){
//       onTap();
//     }, // needed
//         child: Stack(
//
//           children: <Widget>[
//
//             Image.asset(ImageAssets.grid_button,
//               width: MediaQuery.of(context).size.width*.8,
//               fit: BoxFit.cover,
//             ),
//             Center(
//               child: Text(
//                 text,
//                 style: const TextStyle(
//                   color: AppColors.color_textb,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 12,
//                 ),
//               ),
//             )
//           ]
//         ),
//     ),
//   );
// }
//
//
//
//
// // ElevatedButton(
// // onPressed: () {
// // onTap();
// // },
// // style: ButtonStyle(
// // backgroundColor: MaterialStateProperty.resolveWith((states) {
// // if (states.contains(MaterialState.pressed)) {
// // return color_textb;
// // } else {
// // return Colors.transparent;
// // }
// // })
// // ),
// // child: Text(
// // isLogin ? 'Log in' : 'Sign up',
// // style: const TextStyle(
// // color: color_textw,
// // fontWeight: FontWeight.bold,
// // fontSize: 18,
// // ),
// // ),
// // ),
// Widget logoView({required BuildContext context, required double size}) {
//   return Image.asset(ImageAssets.logo,
//       height: MediaQuery.of(context).size.width * size,
//       width: MediaQuery.of(context).size.width * size,
//       fit: BoxFit.cover
//       //'assets/icons/logo.png',
//       );
// }
// Widget typeView({required BuildContext context, required double size,required int index}) {
//   return Image.asset(
//       'assets/${type_data[index].toLowerCase()}.png',
//       // 'assets/assets.png',
//       height: MediaQuery.of(context).size.width * size,
//       width: MediaQuery.of(context).size.width * size,
//       fit: BoxFit.cover
//       //'assets/icons/logo.png',
//       );
// }Widget imagedIcon({required BuildContext context, required String image, required double size}) {
//   return   ImageIcon(
//     AssetImage(image),
//     color: AppColors.color_prime,
//     size: MediaQuery.of(context).size.width * size,
//   );
// }
// Widget button({required BuildContext context, required double size}) {
//   return Image.asset(ImageAssets.button,
//       height: MediaQuery.of(context).size.width * size,
//       width: MediaQuery.of(context).size.width * size,
//       fit: BoxFit.cover,
//
//       //'assets/icons/logo.png',
//       );
// }
// Widget splashView({required BuildContext context, required double size}) {
//   return CircleAvatar(
//     backgroundImage: const AssetImage(ImageAssets.backgroundSplash),
//     radius:  MediaQuery.of(context).size.width * size*0.35,
//     backgroundColor: AppColors.color_card,
//   );
// }
//
// Widget themeSwitch(BuildContext context, bool valuePage, Function onTap) {
//   return Container(
//     child: Switch(
//       value: valuePage,
//       onChanged: (value) {
//         onTap();
//         valuePage = value;
//         if (valuePage)
//           MyApp.of(context)!.changeTheme(ThemeMode.dark);
//         else
//           MyApp.of(context)!.changeTheme(ThemeMode.light);
//       },
//     ),
//   );
//   //The calling method will be like this
//   // themeSwitch(context, _value,(){
//   //   setState(() {
//   //     _value = !_value;
//   //   });
//   // }),
// }
//
// Widget PasswordField(
//     {required TextEditingController controller,
//     required bool passwordVisible,
//     required bool obscureText,
//     required Function onTap}) {
//   return TextFormField(
//       obscureText: obscureText,
//       obscuringCharacter: "*",
//       keyboardType: TextInputType.visiblePassword,
//       controller: controller,
//       decoration: InputDecoration(
//         hintText: 'Password',
//         suffixIcon: IconButton(
//           icon: Icon(passwordVisible ? Icons.visibility : Icons.visibility_off),
//           onPressed: onTap(),
//           // Update the state i.e. toogle the state of passwordVisible variable
//         ),
//       ));
//   //The calling method will be like this
//   // themeSwitch(context, _value,(){
//   //   setState(() {
//   //     _value = !_value;
//   //   });
//   // }),
// }
//
// Widget spaceHeight({required BuildContext context, required double size}) {
//   return SizedBox(
//     height: MediaQuery.of(context).size.height * size * 0.001,
//   );
// }
//
// Widget spaceWidth({required BuildContext context, required double size}) {
//   return SizedBox(
//     width: MediaQuery.of(context).size.width * size * 0.001,
//   );
// }
//
//
//
//
// Widget PieCustom({required BuildContext context,required int index, required Map<String,double> map,required List<Color> colorList}){
//   return PieChart(
//     ringStrokeWidth: 34,
//     chartType: ChartType.ring,
//     chartValuesOptions: const ChartValuesOptions(
//       showChartValueBackground: false,
//       showChartValues: true,
//       showChartValuesInPercentage: true,
//       showChartValuesOutside: false,
//     ),
//     colorList: colorList,
//     dataMap: map,
//
//     chartRadius: MediaQuery.of(context).size.width  / 2.2,
//     chartLegendSpacing: 32,
//     centerText: type_data[index],
//     legendOptions: const LegendOptions(
//       showLegendsInRow: false,
//       legendPosition: LegendPosition.right,
//       showLegends: true,
//       legendShape: BoxShape.circle,
//       legendTextStyle:
//       TextStyle(
//           fontWeight: FontWeight.bold,
//           color: AppColors.color_textb
//       ),
//     ),
//   );
// }