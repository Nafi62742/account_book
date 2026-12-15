// import 'package:account_book/Model/user_model.dart';
// import 'package:account_book/ReuseableWidget/reusuable_widget.dart';
// import 'package:account_book/theme/theme_constants.dart';
// import 'package:dropdown_textfield/dropdown_textfield.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
//
// import '../Controllers/profile_controller.dart';
// import '../ReuseableWidget/form_widgets.dart';
// import '../res/gradient_colors.dart';
// import '../routes/routes_name.dart';
//
//
// class MyProfile extends StatefulWidget {
//   const MyProfile({super.key});
//
//   @override
//   State<MyProfile> createState() => _MyProfileState();
// }
//
// class _MyProfileState extends State<MyProfile> {
//   double fieldSpacing = 7;
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passController = TextEditingController();
//   final TextEditingController _confirmPassController = TextEditingController();
//   late SingleValueDropDownController _cnt;
//   final TextEditingController _dateController = TextEditingController();
//
//   final PageStorageBucket bucket = PageStorageBucket();
//
//   DateTime? _date = DateTime.now();
//   DateTime _presentdate = DateTime.now();
//   String? _day = DateTime.now().day.toString();
//   String? _month = DateTime.now().month.toString();
//   String? _year = DateTime.now().year.toString();
//   String user_name = 'My profile';
//
//   Future<void> _setDate(BuildContext context) async {
//     DateTime? _datePicker = await showDatePicker(
//       context: context,
//       initialDate: _presentdate,
//       firstDate: DateTime(1914),
//       lastDate: DateTime(2040),
//     );
//     if (_datePicker != null && _datePicker != _date) {
//       setState(() {
//         // _date=_datePicker;
//         print(_date); //pickedDate output format => 2021-03-10 00:00:00.000
//         String formattedDate = DateFormat('dd-MM-yyyy').format(_datePicker);
//         print(formattedDate);
//         _day = _date?.day.toString();
//         _month = _date?.month.toString();
//         _year = _date?.year.toString();
//         _dateController.text = formattedDate;
//         print("$_day-$_month-$_year");
//       });
//     }
//   }
//
//   bool _passwordVisible = false;
//   bool _obscureText = true;
//   void _toggle() {
//     setState(() {
//       _obscureText = !_obscureText;
//       _passwordVisible = !_passwordVisible;
//     });
//   }
//
//   bool _passwordVisible2 = false;
//   bool _obscureText2 = true;
//   void _toggle2() {
//     setState(() {
//       _obscureText2 = !_obscureText2;
//       _passwordVisible2 = !_passwordVisible2;
//     });
//   }
//
//   final controller = Get.put(ProfileController());
//
//   @override
//   Widget build(BuildContext context) {
//     TextTheme _textTheme = Theme.of(context).textTheme;
//
//     return Scaffold(
//       body: PageStorage(
//         bucket: bucket,
//         child: SingleChildScrollView(
//           child: Center(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(30.0, 8.0, 30.0, 8.0),
//               child: FutureBuilder(
//                   future: controller.getuserData(),
//                   builder: (context, snapshot) {
//                     if (snapshot.hasData) {
//                       UserModel userData = snapshot.data as UserModel;
//                       _nameController.text = userData.fullName.toString();
//                       _emailController.text = userData.email.toString();
//                       _dateController.text = userData.dob.toString();
//
//                       // UserModel userData= snapshot.data as UserModel;
//                       return snapshot.connectionState != ConnectionState.done
//                           ? SpinKitCircle(
//                               color: AppColors.color_prime,
//                               size: MediaQuery.of(context).size.width * 0.5,
//                             )
//                           : Form(
//                               child: Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: <Widget>[
//                                     spaceHeight(context: context, size: fieldSpacing*4),
//
//                                     Column(
//                                       mainAxisAlignment: MainAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment: MainAxisAlignment.end,
//                                           children: <Widget>[
//
//                                             spaceWidth(context: context, size: 20),
//                                             Container(
//                                               decoration: BoxDecoration(
//
//                                                 color: AppColors.color_card,
//                                                 borderRadius: BorderRadius.circular(15.0)
//                                               ),
//                                               child: IconButton(
//                                                   onPressed: () {
//                                                     {
//                                                       showDialog(context: context,builder: (context) {
//                                                             return Container(
//                                                               child: AlertDialog(
//                                                                 title: Text('Do you wish to log out?'),
//                                                                 actions: [
//                                                                   CustomGridButton(context:context, text: "Yes",
//                                                                       width: 0.2,
//                                                                       height: 0.04,
//                                                                       onTap: () {
//                                                                         FirebaseAuth.instance.signOut().then((value) {
//                                                                           // print('Signed out');
//                                                                           Navigator.pushReplacementNamed(context,RoutesName.login);
//                                                                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                                                                               backgroundColor:AppColors.snackbar_good,
//                                                                               closeIconColor: Colors.white70,
//                                                                               behavior: SnackBarBehavior.floating,
//                                                                               clipBehavior: Clip.hardEdge,
//                                                                               duration: Duration( seconds:2),
//                                                                               content:Text("You are signed out")));
//                                                                         });
//                                                                       }),
//                                                                   spaceWidth(
//                                                                       context:context,
//                                                                       size: 20),
//                                                                   CustomGridButton(
//                                                                       context:context,
//                                                                       text: "No",
//                                                                       width: 0.2,
//                                                                       height: 0.04,
//                                                                       onTap: () {
//                                                                         Navigator.pop(context);
//                                                                       })
//                                                                 ],
//                                                               ),
//                                                             );
//                                                           });
//                                                     }
//                                                   },
//                                                   icon: Icon(Icons.logout,
//                                                     size: MediaQuery.of(context).size.width*0.05,
//                                                     color: AppColors.color_btn,
//                                                   ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//
//                                     spaceHeight(context: context, size: fieldSpacing*4),
//
//                                     Row(
//                                       mainAxisAlignment: MainAxisAlignment.start,
//
//                                       children: <Widget>[
//                                         Icon(Icons.person,
//                                           color: AppColors.color_prime,
//                                         size: MediaQuery.of(context).size.width*0.1,),
//                                         Text(
//                                             "${_nameController.text.trim()}'s Profile",
//                                             style: _textTheme.bodyLarge),
//                                       ],
//                                     ),
//                                     spaceHeight(context: context, size: fieldSpacing),
//                                     TextFieldHeading(text: "User Name",context: context),
//                                     spaceHeight(context: context, size: 5),
//                                     TextFormField(
//                                       controller: _nameController,
//                                       style:  _textTheme.bodyMedium,
//                                       decoration: const InputDecoration(
//                                         label: Icon(Icons.people,
//                                         color: AppColors.color_btn,
//                                         ),
//                                         iconColor: AppColors.color_btn,
//                                       ),
//                                     ),
//                                     spaceHeight(context: context, size: fieldSpacing),
//                                     TextFieldHeading(text: "Email",context: context),
//                                     spaceHeight(context: context, size: 5),
//                                     TextFormField(
//                                       controller: _emailController,
//                                       style:  _textTheme.bodyMedium,
//                                       decoration: const InputDecoration(
//                                         label: Icon(Icons.email,
//                                           color: AppColors.color_btn,),
//                                         iconColor: AppColors.color_btn,
//                                       ),
//                                     ),
//                                     spaceHeight(context: context, size: fieldSpacing),
//                                     TextFieldHeading(text: "Date of Birth",context: context),
//                                     spaceHeight(context: context, size: 5),
//                                     TextFormField(
//                                       // initialValue: userData.dob,
//                                       keyboardType: TextInputType.datetime,
//                                       readOnly: true,
//                                       controller: _dateController,
//                                       style:  _textTheme.bodyMedium
//                                       ,
//                                       onTap: () {
//                                         _setDate(context);
//                                       },
//                                       decoration: InputDecoration(
//                                         label: const Icon(Icons.date_range,
//                                           color: AppColors.color_btn,),
//                                         iconColor: AppColors.color_btn,
//                                         // hintText: _date.day.toString(),
//                                         //  hintText: '$_day-$_month-$_year',
//                                         hintText: _dateController.text,
//                                       ),
//                                     ),
//                                     spaceHeight(context: context, size: fieldSpacing),
//                                     TextFieldHeading(text: "Password",context: context),
//                                     spaceHeight(context: context, size: 5),
//                                     TextFormField(
//                                         obscureText: _obscureText,
//                                         obscuringCharacter: "*",
//                                         keyboardType:
//                                             TextInputType.visiblePassword,
//                                         controller: _passController,
//                                         decoration: InputDecoration(
//                                           hintText: 'Password',
//                                           suffixIcon: IconButton(
//                                             icon: Icon(_passwordVisible
//                                                 ? Icons.visibility
//                                                 : Icons.visibility_off),
//                                             onPressed: _toggle,
//                                             // Update the state i.e. toogle the state of passwordVisible variable
//                                           ),
//                                         )),
//                                     spaceHeight(context: context, size: fieldSpacing),
//                                     TextFieldHeading(text: "Confirm Password",context: context),
//                                     spaceHeight(context: context, size: 5),
//                                     TextFormField(
//                                         obscureText: _obscureText2,
//                                         obscuringCharacter: "*",
//                                         keyboardType:
//                                             TextInputType.visiblePassword,
//                                         controller: _confirmPassController,
//                                         decoration: InputDecoration(
//                                           hintText: 'Confirm Password',
//                                           suffixIcon: IconButton(
//                                             icon: Icon(_passwordVisible2
//                                                 ? Icons.visibility
//                                                 : Icons.visibility_off),
//                                             onPressed: _toggle2,
//                                             // Update the state i.e. toogle the state of passwordVisible variable
//                                           ),
//                                         )),
//
//                                     CustomButton(
//                                         context: context,
//                                         text: "Update",
//                                         width: 0.7,
//                                         height: 0.05,
//                                         onTap: () async {
//                                           print('Updated Profile');
//
//                                           final userDataUpdated = UserModel(
//                                               email:
//                                                   _emailController.text.trim(),
//                                               dob: _dateController.text.trim(),
//                                               fullName:
//                                                   _nameController.text.trim(),
//                                               id: userData.id);
//                                           await controller
//                                               .updateRecord(userDataUpdated);
//                                         }),
//                                     // ElevatedButton(
//                                     //   onPressed: () async {
//                                     //     print('Updated Profile');
//                                     //
//                                     //     final userDataUpdated = UserModel(
//                                     //         email: _emailController.text.trim(),
//                                     //         dob: _dateController.text.trim(),
//                                     //         fullName:
//                                     //             _nameController.text.trim(),
//                                     //         id: userData.id);
//                                     //     await controller
//                                     //         .updateRecord(userDataUpdated);
//                                     //     // Navigator.pushReplacementNamed(context,'/my_profile');
//                                     //   },
//                                     //     style: ButtonStyle(
//                                     //
//                                     //         padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
//                                     //             EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width*0.1,
//                                     //                 vertical: MediaQuery.of(context).size.height *0.02)),
//                                     //     ),
//                                     //
//                                     //   // child: const Text("Sign out"),
//                                     //   child: Text('Update Profile'),
//                                     // )
//                                   ],
//                                 ),
//                               ),
//                             );
//                     } else {
//                       return  Form(
//                         child: Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: <Widget>[
//                               spaceHeight(context: context, size: fieldSpacing*4),
//
//                               Column(
//                                 mainAxisAlignment: MainAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.end,
//                                     children: <Widget>[
//
//                                       spaceWidth(context: context, size: 20),
//                                       Container(
//                                         decoration: BoxDecoration(
//
//                                             color: AppColors.color_card,
//                                             borderRadius: BorderRadius.circular(15.0)
//                                         ),
//                                         child: IconButton(
//                                           onPressed: () {
//                                             {
//                                               showDialog(context: context,builder: (context) {
//                                                 return Container(
//                                                   child: AlertDialog(
//                                                     title: Text('Do you wish to log out?'),
//                                                     actions: [
//                                                       CustomGridButton(context:context, text: "Yes",
//                                                           width: 0.2,
//                                                           height: 0.04,
//                                                           onTap: () {}
//                                                       ),
//                                                       spaceWidth(
//                                                           context:context,
//                                                           size: 20),
//                                                       CustomGridButton(
//                                                           context:context,
//                                                           text: "No",
//                                                           width: 0.2,
//                                                           height: 0.04,
//                                                           onTap: () {
//                                                             Navigator.pop(context);
//                                                           })
//                                                     ],
//                                                   ),
//                                                 );
//                                               });
//                                             }
//                                           },
//                                           icon: Icon(Icons.logout,
//                                             size: MediaQuery.of(context).size.width*0.05,
//                                             color: AppColors.color_btn,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//
//                               spaceHeight(context: context, size: fieldSpacing*4),
//
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.start,
//
//                                 children: <Widget>[
//                                   Icon(Icons.person,
//                                     color: AppColors.color_prime,
//                                     size: MediaQuery.of(context).size.width*0.1,),
//                                   Text(
//                                       "User's Profile",
//                                       style: _textTheme.bodyLarge),
//                                 ],
//                               ),
//                               spaceHeight(context: context, size: fieldSpacing),
//                               TextFieldHeading(text: "User Name",context: context),
//                               spaceHeight(context: context, size: 5),
//                               TextFormField(
//                                 controller: _nameController,
//                                 style:  _textTheme.bodyMedium,
//                                 decoration: const InputDecoration(
//                                   label: Icon(Icons.people,
//                                     color: AppColors.color_btn,
//                                   ),
//                                   iconColor: AppColors.color_btn,
//                                 ),
//                               ),
//                               spaceHeight(context: context, size: fieldSpacing),
//                               TextFieldHeading(text: "Email",context: context),
//                               spaceHeight(context: context, size: 5),
//                               TextFormField(
//                                 controller: _emailController,
//                                 style:  _textTheme.bodyMedium,
//                                 decoration: const InputDecoration(
//                                   label: Icon(Icons.email,
//                                     color: AppColors.color_btn,),
//                                   iconColor: AppColors.color_btn,
//                                 ),
//                               ),
//                               spaceHeight(context: context, size: fieldSpacing),
//                               TextFieldHeading(text: "Date of Birth",context: context),
//                               spaceHeight(context: context, size: 5),
//                               TextFormField(
//                                 // initialValue: userData.dob,
//                                 keyboardType: TextInputType.datetime,
//                                 readOnly: true,
//                                 controller: _dateController,
//                                 style:  _textTheme.bodyMedium
//                                 ,
//                                 onTap: () {
//                                   _setDate(context);
//                                 },
//                                 decoration: InputDecoration(
//                                   label: const Icon(Icons.date_range,
//                                     color: AppColors.color_btn,),
//                                   iconColor: AppColors.color_btn,
//                                   // hintText: _date.day.toString(),
//                                   //  hintText: '$_day-$_month-$_year',
//                                   hintText: _dateController.text,
//                                 ),
//                               ),
//                               spaceHeight(context: context, size: fieldSpacing),
//                               TextFieldHeading(text: "Password",context: context),
//                               spaceHeight(context: context, size: 5),
//                               TextFormField(
//                                   obscureText: _obscureText,
//                                   obscuringCharacter: "*",
//                                   keyboardType:
//                                   TextInputType.visiblePassword,
//                                   controller: _passController,
//                                   decoration: InputDecoration(
//                                     hintText: 'Password',
//                                     suffixIcon: IconButton(
//                                       icon: Icon(_passwordVisible
//                                           ? Icons.visibility
//                                           : Icons.visibility_off),
//                                       onPressed: _toggle,
//                                       // Update the state i.e. toogle the state of passwordVisible variable
//                                     ),
//                                   )),
//                               spaceHeight(context: context, size: fieldSpacing),
//                               TextFieldHeading(text: "Confirm Password",context: context),
//                               spaceHeight(context: context, size: 5),
//                               TextFormField(
//                                   obscureText: _obscureText2,
//                                   obscuringCharacter: "*",
//                                   keyboardType:
//                                   TextInputType.visiblePassword,
//                                   controller: _confirmPassController,
//                                   decoration: InputDecoration(
//                                     hintText: 'Confirm Password',
//                                     suffixIcon: IconButton(
//                                       icon: Icon(_passwordVisible2
//                                           ? Icons.visibility
//                                           : Icons.visibility_off),
//                                       onPressed: _toggle2,
//                                       // Update the state i.e. toogle the state of passwordVisible variable
//                                     ),
//                                   )),
//
//                               CustomButton(
//                                   context: context,
//                                   text: "Update",
//                                   width: 0.7,
//                                   height: 0.05,
//                                   onTap: () async {
//                                     print('Updated Profile');
//
//
//                                   }),
//                               // ElevatedButton(
//                               //   onPressed: () async {
//                               //     print('Updated Profile');
//                               //
//                               //     final userDataUpdated = UserModel(
//                               //         email: _emailController.text.trim(),
//                               //         dob: _dateController.text.trim(),
//                               //         fullName:
//                               //             _nameController.text.trim(),
//                               //         id: userData.id);
//                               //     await controller
//                               //         .updateRecord(userDataUpdated);
//                               //     // Navigator.pushReplacementNamed(context,'/my_profile');
//                               //   },
//                               //     style: ButtonStyle(
//                               //
//                               //         padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
//                               //             EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width*0.1,
//                               //                 vertical: MediaQuery.of(context).size.height *0.02)),
//                               //     ),
//                               //
//                               //   // child: const Text("Sign out"),
//                               //   child: Text('Update Profile'),
//                               // )
//                             ],
//                           ),
//                         ),
//                       );
//                     }
//                   }),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
