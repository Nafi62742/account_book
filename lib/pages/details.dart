// import 'dart:convert';
//
// import 'package:account_book/Model/account_api_model/accounts.dart';
//
// import 'package:account_book/res/catagory_list.dart';
//
// import 'package:dropdown_textfield/dropdown_textfield.dart';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:http/http.dart' as http;
//
//
// import '../Controllers/home_controller.dart';
// import '../Controllers/profile_controller.dart';
// import '../Model/user_model.dart';
// import '../ReuseableWidget/form_widgets.dart';
// import '../ReuseableWidget/reusuable_widget.dart';
// import '../res/gradient_colors.dart';
//
// class MoreDetails extends StatefulWidget {
//
//   const MoreDetails({super.key,this.uId});
//
//   final String? uId;
//
//   @override
//   State<MoreDetails> createState() => _MoreDetailsState();
// }
//
// class _MoreDetailsState extends State<MoreDetails> {
//
//   double fieldSpacing = 10;
//   Accounts Acc = new Accounts();
//
//
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _amountController = TextEditingController();
//   // final TextEditingController _passController = TextEditingController();
//   final TextEditingController _catagoryController = TextEditingController();
//   // final TextEditingController _confirmPassController = TextEditingController();
//   final TextEditingController _dateController = TextEditingController();
//   final TextEditingController _memoController = TextEditingController();
//
//
//   DateTime? _date =DateTime.now();
//   DateTime _presentdate =DateTime.now();
//   String? _day = DateTime.now().day.toString();
//   String? _month = DateTime.now().month.toString();
//   String? _year = DateTime.now().year.toString();
//   int dataIndex=0;
//   int catIndex =0;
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
//         String formattedDate = DateFormat('yyyy-MM-dd').format(_datePicker);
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
//   List<Accounts> localAssetsList = [];
//   List<DateTime> DateTimeFound = [];
//   Future apiCall() async {
//     http.Response response;
//     response = await http.get(
//         Uri.parse(apiUrl2));
//
//     final List<dynamic> jsonData = json.decode(response.body);
//     List<Accounts> localAssets =
//     jsonData.map((json) => Accounts.fromJson(json)).toList();
//     // print(response.body);
//     setState(() {
//       localAssetsList = localAssets;
//       // _dateController.text=localAssetsList[homeController.index].date;
//       dataIndex = localAssetsList[homeController.index].datatype!.toInt();
//       catIndex = localAssetsList[1].category!.toInt();
//     });
//
//     int len  = localAssetsList.length-1;
//     print(localAssetsList[len].date);
//     for(int i=0;i<=len;i++){
//
//     }
//
//     print(dataIndex);
//     print(catIndex);
//
//   }
//
//   late SingleValueDropDownController _cnt;
//   late MultiValueDropDownController _cntMulti;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     _cnt = SingleValueDropDownController();
//     _cntMulti = MultiValueDropDownController();
//     _amountController.text=homeController.amount.toString();
//     // _amountController.text="¥";
//     // _cnt.clearDropDown();
//     _cnt.dropDownValue=DropDownValueModel(name: category_data[homeController.category.toInt()], value: 0);
//     //     value: category_data[localAssetsList[1].datatype!.toInt()]);
//     apiCall();
//     super.initState();
//   }
//   HomeController homeController = Get.put(HomeController());
//   // _cnt.dropDownValue=DropDownValueModel(name:category_data[localAssetsList[1].datatype!.toInt()],
//   //     value: category_data[localAssetsList[1].datatype!.toInt()]);
//
//
//   final controller = Get.put(ProfileController());
//   @override
//   Widget build(BuildContext context) {
//     TextTheme _textTheme = Theme.of(context).textTheme;
//
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColors.color_card,
//         title: Text('More Details',
//         style: _textTheme.bodyLarge,
//         ),
//
//         centerTitle: true,
//         leading: IconButton(icon: const Icon(Icons.arrow_back,
//             color: AppColors.color_prime),
//           onPressed: (){
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       // drawer: MyDrawer(),
//       body: SingleChildScrollView(
//         child: Center(
//           child: Column(
//             children: [
//
//               Padding(
//                 padding: EdgeInsets.all(8.0),
//                 child:
//                       localAssetsList.isEmpty ? Center(
//                         child: SpinKitCircle(
//                             color: AppColors.color_prime,
//                             size: MediaQuery.of(context).size.width*.01,
//                           ),
//                       ) :
//
//                         Form(child: Column(
//                           children: <Widget>[
//                             spaceHeight(context: context, size: fieldSpacing),
//
//                             typeView(context: context,size: 0.4,index: dataIndex),
//                             TextFieldHeading(text: "Account Type",context: context),
//                             TextFormField(
//                               initialValue:
//                               homeController.index==0?type_data[localAssetsList[3].datatype!.toInt()]
//                                   : type_data[localAssetsList[homeController.index].datatype!.toInt()],
//                               style: _textTheme.bodyMedium,
//                               decoration: const InputDecoration(
//
//                               ),
//
//                             ),
//
//                             spaceHeight(context: context, size: fieldSpacing),
//                             TextFieldHeading(text: "Date",context: context),
//
//                             TextFormField(
//                               keyboardType: TextInputType.datetime,
//                               readOnly: true,
//                               controller: _dateController,
//                               onTap: () {
//                                 // _restorableDatePickerRouteFuture.present();
//                                 _setDate(context);
//                               },
//                               decoration: InputDecoration(
//                                 // hintText: _date.day.toString(),
//                                 hintText: homeController.date,
//                               ),
//                             ),
//
//                             // imagedIcon(context: context,image: ,size: 20),
//                             spaceHeight(context: context, size: fieldSpacing),
//                             TextFieldHeading(text: "Amount",context: context),
//                             TextFormField(
//
//                               keyboardType: TextInputType.number,
//                               controller: _amountController,
//
//                               decoration: const InputDecoration(
//                                 prefixIcon: Icon(Icons.currency_yen_rounded),
//                                 iconColor: AppColors.color_textb,
//                                 prefixIconColor: AppColors.color_textb
//                                 // hintText: '¥ ${homeController.amount}',
//                               ),
//                             ),
//                             spaceHeight(context: context, size: fieldSpacing),
//                             TextFieldHeading(text: "Data Type",context: context),
//
//
//                             DropDownTextField(
//
//                               // initialValue: homeController.index==0?category_data[localAssetsList[3].category!.toInt()]
//                               //     : category_data[localAssetsList[homeController.index].category!.toInt()],
//                               controller: _cnt,
//                               clearOption: true,
//                               enableSearch: false,
//                               dropdownColor: Colors.blueGrey[100],
//
//                               searchDecoration: const InputDecoration(
//                                   hintText: "Select Catagory"),
//                               validator: (value) {
//                                 if (value == null) {
//                                   return "Required field";
//                                 } else {
//                                   return "null";
//                                 }
//                               },
//                               dropDownItemCount: category_data.length,
//                               dropDownList:
//
//                               [
//                                 DropDownValueModel(name: category_data[0], value: 0),
//                                 DropDownValueModel(name: category_data[1], value: 1,
//                                     toolTipMsg:
//                                     "DropDownButton is a widget that we can use to select one unique value from a set of values"),
//                                 DropDownValueModel(name: category_data[2], value: 2),
//                                 DropDownValueModel(name: category_data[3], value: 3),
//                                 // DropDownValueModel(name: category_data[4], value: 4),
//                                 // DropDownValueModel(name: category_data[5], value: 5),
//                                 // DropDownValueModel(name: category_data[6], value: 6),
//                               ],
//                               onChanged: (val) {
//                                 setState(() {
//                                   // print(_cnt.dropDownValue!.value.toString());
//                                   // _cnt.dropDownValue!.value=homeController.index.toString();
//                                   _catagoryController.text=_cnt.dropDownValue!.value.toString();
//                                 });
//
//                               },
//                             ),
//                             spaceHeight(context: context, size: fieldSpacing),
//                             TextFieldHeading(text: "Memo Memo",context: context),
//                             TextFormField(
//                               keyboardType: TextInputType.text,
//                               maxLength: 200,
//
//                               controller: _memoController,
//                               onTap: () {
//
//                               },
//                               decoration: InputDecoration(
//
//                                 helperMaxLines: 10,
//                                 // hintText: _date.day.toString(),
//                                 hintText: homeController.memo,
//                               ),
//                             ),
//                             spaceHeight(context: context, size: 10),
//                             CustomButton(context: context,
//                                 text: "Update",
//                                 width: 0.7,
//                                 height: 0.05,
//                                 onTap: () async{
//                                   print('Add account');
//                                   // Navigator.pushReplacementNamed(context,'/my_profile');
//                                 }),
//                             spaceHeight(context: context, size: fieldSpacing),
//                             TextFieldHeading(text: "Admin Memo",context: context),
//                             TextFormField(
//                               keyboardType: TextInputType.text,
//                               maxLength: 200,
//
//                               controller: _memoController,
//                               onTap: () {
//
//                               },
//                               decoration: const InputDecoration(
//
//                                 helperMaxLines: 10,
//
//                                 hintText: 'Admin comments will be here',
//                               ),
//                             ),
//
//                           ],
//                         )
//                         )
//
//               ),
//
//             ],
//           ),
//
//         ),
//       ),
//     );
//   }
// }
