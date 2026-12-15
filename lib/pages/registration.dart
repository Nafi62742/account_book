//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:account_book/Model/user_model.dart';
// import 'package:account_book/Model/user_repository.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../ReuseableWidget/form_widgets.dart';
//
// import '../ReuseableWidget/reusuable_widget.dart';
// import 'package:dropdown_textfield/dropdown_textfield.dart';
//
// import '../res/gradient_colors.dart';
// import '../utils/Components/login_widgets.dart';
//
// class Reg extends StatefulWidget {
//   const Reg({super.key,this.restorationId});
//   final String? restorationId;
//   @override
//   State<Reg> createState() => _RegState();
// }
//
// class _RegState extends State<Reg> {
//
//   double fieldSpacing =10;
//
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passController = TextEditingController();
//   final TextEditingController _confirmPassController = TextEditingController();
//   final TextEditingController _dateController = TextEditingController();
//
//
//
//   String? get restorationId => widget.restorationId;
//
//
//
//
//   // final RestorableDateTime _selectedDate =
//   // RestorableDateTime(DateTime(2021, 7, 25));
//   // late final RestorableRouteFuture<DateTime?> _restorableDatePickerRouteFuture =
//   // RestorableRouteFuture<DateTime?>(
//   //   onComplete: _selectDate,
//   //   onPresent: (NavigatorState navigator, Object? arguments) {
//   //     return navigator.restorablePush(
//   //       _datePickerRoute,
//   //       arguments: _selectedDate.value.millisecondsSinceEpoch,
//   //     );
//   //   },
//   // );
//   //
//   // @pragma('vm:entry-point')
//   // static Route<DateTime> _datePickerRoute(
//   //     BuildContext context,
//   //     Object? arguments,
//   //     ) {
//   //   return DialogRoute<DateTime>(
//   //     context: context,
//   //     builder: (BuildContext context) {
//   //       return DatePickerDialog(
//   //         restorationId: 'date_picker_dialog',
//   //         initialEntryMode: DatePickerEntryMode.calendarOnly,
//   //         initialDate: DateTime.fromMillisecondsSinceEpoch(arguments! as int),
//   //         firstDate: DateTime(2021),
//   //         lastDate: DateTime(2022),
//   //       );
//   //     },
//   //   );
//   // }
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     _passController.dispose();
//     _emailController.dispose();
//     _confirmPassController.dispose();
//     _nameController.dispose();
//
//     super.dispose();
//   }
//   String dropdownvalue = 'Item 1';
//   var items = [
//     'Item 1',
//     'Item 2',
//     'Item 3',
//     'Item 4',
//     'Item 5',
//   ];
//   late SingleValueDropDownController _cnt;
//   late MultiValueDropDownController _cntMulti;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     _cnt = SingleValueDropDownController();
//     _cntMulti = MultiValueDropDownController();
//     super.initState();
//   }
//
//   DateTime? _date =DateTime.now();
//   DateTime _presentdate =DateTime.now();
//   String? _day = DateTime.now().day.toString();
//   String? _month = DateTime.now().month.toString();
//   String? _year = DateTime.now().year.toString();
//
//   Future<void> _setDate(BuildContext context) async {
//     DateTime? _datePicker = await showDatePicker(
//         context: context,
//       initialDate: _presentdate,
//         firstDate: DateTime(1914),
//         lastDate: DateTime(2040),
//     ) ;
//     if(_datePicker!=null &&_datePicker!=_date){
//       setState(() {
//         // _date=_datePicker;
//         print(_date);  //pickedDate output format => 2021-03-10 00:00:00.000
//         String formattedDate = DateFormat('dd-MM-yyyy').format(_datePicker);
//         print(formattedDate);
//         _day = _date?.day.toString();
//         _month = _date?.month.toString();
//         _year = _date?.year.toString();
//         _dateController.text=formattedDate;
//         print("$_day-$_month-$_year");
//       });
//     }
//   }
//
//   bool _passwordVisible= false;
//   bool _obscureText = true;
//   bool _passwordVisible2= false;
//   bool _obscureText2 = true;
//   void _toggle() {
//     setState(() {
//       _obscureText = !_obscureText;
//       _passwordVisible = !_passwordVisible;
//     });
//   }
//
//   void _toggle2() {
//     setState(() {
//       _obscureText2= !_obscureText2;
//       _passwordVisible2 = !_passwordVisible2;
//     });
//   }
//
//
//   Future<void> addUserDetails(String name,
//       String email,
//       String pass
//       ) async{
//     await FirebaseFirestore.instance.collection('users').add({
//       'name' : name,
//       'email' : email,
//       'password' : pass,
//     });
//   }
//   Future<void> createUserDetails(UserModel user) async{
//     await UserRepo().createUser(user);
//   }
//   @override
//   Widget build(BuildContext context) {
//     TextTheme _textTheme = Theme.of(context).textTheme;
//     return Scaffold(
//       // appBar: AppBar(
//       //   // leading: _widgetOptions[_selectedIndex],
//       //   backgroundColor: Colors.transparent,
//       //   centerTitle: true,
//       //   toolbarHeight: 2,
//       //
//       // ),
//
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(
//               30.0,
//               8.0,
//               30.0,
//               8.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: <Widget>[
//               spaceHeight(context: context, size: fieldSpacing*3),
//               logoView(context: context,size: .5),
//               spaceHeight(context: context, size: fieldSpacing),
//               Text('Register Now',
//                   style:_textTheme.bodyLarge
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "User Name",context: context),
//               TextFormField(
//                 keyboardType: TextInputType.text,
//                 style:  _textTheme.bodyMedium,
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   hintText: 'Name',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Mail Address",context: context),
//               TextFormField(
//                 keyboardType: TextInputType.emailAddress,
//                 controller: _emailController,
//                 style:  _textTheme.bodyMedium,
//
//                 decoration: const InputDecoration(
//                   hintText: 'name@domain.com',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Mail Address",context: context),
//               TextFormField(
//                 keyboardType: TextInputType.datetime,
//                 readOnly: true,
//                 controller: _dateController,
//                 onTap: () {
//                   // _restorableDatePickerRouteFuture.present();
//                   _setDate(context);
//
//                 },
//                 decoration: InputDecoration(
//                   label: const Icon(Icons.date_range,
//                     color: AppColors.color_btn,),
//                   iconColor: AppColors.color_btn,
//                   // hintText: _date.day.toString(),
//                   hintText: '$_day-$_month-$_year',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Write password",context: context),
//
//               TextFormField(
//                   obscureText: _obscureText,
//                   obscuringCharacter: "*",
//                   keyboardType: TextInputType.visiblePassword,
//                   style:  _textTheme.bodyMedium,
//                   controller: _passController,
//                   decoration: InputDecoration(
//                     hintText: 'Password',
//
//                     suffixIcon: IconButton(icon: Icon(
//                         _passwordVisible?Icons.visibility:Icons.visibility_off,
//                         color: AppColors.color_btn,
//                     ),
//                       onPressed: _toggle,
//                       // Update the state i.e. toogle the state of passwordVisible variable
//
//                     ),
//                   )
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Confirm",context: context),
//
//               TextFormField(
//                   obscureText: _obscureText2,
//                   obscuringCharacter: "*",
//                   keyboardType: TextInputType.visiblePassword,
//                   controller: _confirmPassController,
//                   style:  _textTheme.bodyMedium,
//                   decoration: InputDecoration(
//                     hintText: 'Confirm Password',
//                     suffixIcon: IconButton(icon: Icon(
//                         _passwordVisible2?Icons.visibility:Icons.visibility_off,
//                       color: AppColors.color_btn,),
//                       onPressed: _toggle2,
//                       // Update the state i.e. toogle the state of passwordVisible variable
//
//                     ),
//                   )
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//
//               LoginRegButton(context, false,(){
//                 if(_passController.text==_confirmPassController.text){
//                   FirebaseAuth.instance.createUserWithEmailAndPassword(
//                       email: _emailController.text,
//                       password: _passController.text).then((value){
//                     final user =UserModel(
//                       email: _emailController.text.trim(),
//                       fullName: _nameController.text.trim(),
//                       dob: _dateController.text.trim(),
//                     );
//                     createUserDetails(user);
//
//                     Navigator.pop(context);
//                     Navigator.pushReplacementNamed(context, '/footer');
//                   }
//                   ).onError((error, stackTrace){
//                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//                         backgroundColor: Colors.teal,
//                         closeIconColor: Colors.white70,
//                         behavior: SnackBarBehavior.floating,
//                         clipBehavior: Clip.hardEdge,
//                         duration: const Duration(seconds: 2),
//                         content:
//                         Text('Something wrong here: $error')));
//
//                     print('Something wrong here: $error');
//                   }
//                   );
//                 }
//                 else {
//                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//                       backgroundColor: AppColors.color_btn_error.withOpacity(0.7),
//                       behavior: SnackBarBehavior.floating,
//                       closeIconColor: Colors.white70,
//                       clipBehavior: Clip.hardEdge,
//                       duration: Duration(seconds: 2),
//                       content:
//                       Text('Password doesnt match')));
//                 }
//
//               }),
//               spaceHeight(context: context, size: 0.005),
//               signUpOption(false,context),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
