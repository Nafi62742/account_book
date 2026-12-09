// import 'package:dropdown_textfield/dropdown_textfield.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
//
// import '../Controllers/profile_controller.dart';
// import '../Model/user_model.dart';
// import '../ReuseableWidget/form_widgets.dart';
// import '../ReuseableWidget/reusuable_widget.dart';
// import '../res/gradient_colors.dart';
//
// class Add_data extends StatefulWidget {
//   const Add_data({super.key});
//
//   @override
//   State<Add_data> createState() => _Add_dataState();
// }
//
// class _Add_dataState extends State<Add_data> {
//   double fieldSpacing = 10;
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _amountController = TextEditingController();
//   final TextEditingController _dataTypeController = TextEditingController();
//   final TextEditingController _catagoryController = TextEditingController();
//   final TextEditingController _dateController = TextEditingController();
//   final TextEditingController _memoController = TextEditingController();
//   DateTime? _date =DateTime.now();
//   DateTime _presentdate =DateTime.now();
//   String? _day = DateTime.now().day.toString();
//   String? _month = DateTime.now().month.toString();
//   String? _year = DateTime.now().year.toString();
//   Future<void> _setDate(BuildContext context) async {
//     DateTime? _datePicker = await showDatePicker(
//       context: context,
//       initialDate: _presentdate,
//       firstDate: DateTime(1914),
//       lastDate: DateTime(2040),
//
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
//   final controller = Get.put(ProfileController());
//   late SingleValueDropDownController _cnt;
//   late MultiValueDropDownController _cntMulti;
//   late SingleValueDropDownController _cnt2;
//   late MultiValueDropDownController _cntMulti2;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     _cnt = SingleValueDropDownController();
//     _cntMulti = MultiValueDropDownController();
//     _cnt2 = SingleValueDropDownController();
//     _cntMulti2 = MultiValueDropDownController();
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     TextTheme _textTheme = Theme.of(context).textTheme;
//     return Scaffold(
//       // appBar: AppBar(
//       //   actions: [
//       //
//       //   ],
//       //   title: Text('Add new account'),
//       //   centerTitle: true,
//       // ),
//       // drawer: MyDrawer(),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(
//               30.0,
//               8.0,
//               30.0,
//               8.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.start,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: <Widget>[
//               spaceHeight(context: context, size: fieldSpacing*2.5),
//               logoView(context: context,size: .25),
//               spaceHeight(context: context, size: fieldSpacing*2),
//
//               Text('Add new account',
//                   style:_textTheme.bodyLarge
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Data Type",context: context),
//               DropDownTextField(
//                 // initialValue: "name4",
//                 controller: _cnt,
//                 clearOption: true,
//                 enableSearch: false,
//                 clearIconProperty: IconProperty(
//                   color: AppColors.color_btn
//                 ),
//                 dropdownColor: Colors.blueGrey[100],
//
//                 searchDecoration: const InputDecoration(
//                     hintText: "Select Category"),
//                 validator: (value) {
//                   if (value == null) {
//                     return "Required field";
//                   } else {
//                     return null;
//                   }
//                 },
//                 dropDownItemCount: 3,
//                 dropDownList: const [
//                   DropDownValueModel(name: 'income', value: "income"),
//                   DropDownValueModel(name: 'spending', value: "spending",
//                       toolTipMsg:
//                       "DropDownButton is a widget that we can use to select one unique value from a set of values"),
//                   DropDownValueModel(name: 'assets', value: "assets"),
//                 ],
//                 onChanged: (val) {
//                   setState(() {
//                     // print(_cnt.dropDownValue!.value.toString());
//                     _dataTypeController.text=_cnt.dropDownValue!.value.toString();
//                   });
//
//                 },
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//
//               TextFieldHeading(text: "Transaction Date",context: context),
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
//                   // hintText: _date.day.toString(),
//                   hintText: '$_day-$_month-$_year',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//
//               TextFieldHeading(text: "Amount",context: context),
//
//               TextFormField(
//                 keyboardType: TextInputType.number,
//                 controller: _amountController,
//                 decoration: const InputDecoration(
//                   hintText: 'Enter a valid amount',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Catagory Type",context: context),
//               DropDownTextField(
//                 controller: _cnt2,
//                 clearOption: true,
//                 enableSearch: false,
//                 dropdownColor: AppColors.color_card,
//                 searchDecoration: const InputDecoration(
//                     hintText: "Select Catagory"),
//                 validator: (value) {
//                   if (value == null) {
//                     return "Required field";
//                   } else {
//                     return null;
//                   }
//                 },
//                 dropDownItemCount: 3,
//                 dropDownList: const [
//                   DropDownValueModel(name: 'Food', value: "Food"),
//                   DropDownValueModel(name: 'Transport', value: "Transport",
//                       toolTipMsg:"DropDownButton is a widget that we can use to select one unique value from a set of values"),
//                   DropDownValueModel(name: 'Medicine', value: "Medicine"),
//                 ],
//                 onChanged: (val) {
//                   setState(() {
//                     // print(_cnt2.dropDownValue!.value.toString());
//                     _catagoryController.text=_cnt2.dropDownValue!.value.toString();
//                   });
//
//                 },
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               TextFieldHeading(text: "Memo",context: context),
//               TextFormField(
//                 keyboardType: TextInputType.text,
//               maxLength: 200,
//
//                 controller: _memoController,
//                 onTap: () {
//
//                 },
//                 decoration: const InputDecoration(
//
//                   helperMaxLines: 10,
//                   // hintText: _date.day.toString(),
//                   hintText: 'About account',
//                 ),
//               ),
//               spaceHeight(context: context, size: fieldSpacing),
//               CustomButton(context: context,
//                   text: "Add account",
//                   width: 0.7,
//                   height: 0.05,
//                   onTap: () async{
//
//                         // final user =UserModel(
//                         //   email: _emailController.text.trim(),
//                         //   fullName: _nameController.text.trim(),
//                         //   dob: _dateController.text.trim(),
//                         // );
//                         // createUserDetails(user);
//
//                         // Navigator.pop(context);
//                         // Navigator.pushReplacementNamed(context, '/footer');
//
//                     print('Add account');
//                     // Navigator.pushReplacementNamed(context,'/my_profile');
//                   }),
//               spaceHeight(context: context, size: fieldSpacing*3),
//
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
