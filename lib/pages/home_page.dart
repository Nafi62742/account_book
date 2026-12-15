// import 'dart:convert';
// import 'package:account_book/Controllers/profile_controller.dart';
// import 'package:account_book/Model/account_api_model/accounts.dart';
// import 'package:account_book/Model/user_model.dart';
// import 'package:account_book/routes/routes_name.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import '../Controllers/home_controller.dart';
// import '../Controllers/user_controller.dart';
// import '../ReuseableWidget/reusuable_widget.dart';
// import '../repository/auth.dart';
// import '../res/catagory_list.dart';
//
// import 'package:http/http.dart' as http;
//
// import '../res/gradient_colors.dart';
//
// class HomePage extends StatefulWidget {
//   const HomePage({super.key});
//
//   @override
//   State<HomePage> createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage> {
//   final controller = Get.put(ProfileController());
//
//
//   final PageStorageBucket bucket = PageStorageBucket();
//
//   int currentTab =1 ;
//
//   //date time
//   final TextEditingController _dateController = TextEditingController();
//   String firstIndexformates='';
//   final DateTime? _date =DateTime.now();
//   DateTime firstIndexDate=DateTime.now();
//   DateTime _presentdate =DateTime.now();
//   String? _day = DateTime.now().day.toString();
//   String? _month = DateTime.now().month.toString();
//   String? _year = DateTime.now().year.toString();
//
//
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
//   UserController userController = Get.put(UserController());
//
//   int len=0;
//   double totalIncome=0;
//   double total=0;
//
//   double totalSpendings=0;
//   List<Accounts> localAssetsList = [];
//   List<Accounts> userAssetsList = [];
//   List<Accounts> datedAccountList = [];
//   List<String> dateList = [];
//   List<DateTime> dateTimeList = [];
//   int dateIndex=0;
//
//   Future apiCall() async {
//     http.Response response;
//     response = await http.get(
//         Uri.parse(apiUrl2));
//
//     final List<dynamic> jsonData = json.decode(response.body);
//     List<Accounts> localAssets =
//     jsonData.map((json) => Accounts.fromJson(json)).toList();
//     // print(response.body);
//     // print(localAssetsList[0].date);
//     setState(() {
//       localAssetsList = localAssets;
//       // localAssetsList.single.date=localAssetsList.single.date?.substring(0,10);
//       len  = localAssetsList.length;
//       firstIndexDate=DateTime.parse(localAssetsList[0].date.toString());
//       firstIndexformates = DateFormat('yyyy-MM').format(firstIndexDate);
//
//       print(Auth().currentUser?.email);
//       for(int i=0;i<len;i++){
//         // DateTime currentIndex = DateTime.parse(localAssetsList[i].date.toString());
//         if(localAssetsList[i].datatype!.toInt()==0 &&
//             Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()){
//           totalIncome+=localAssetsList[i].amount!.toDouble();
//         }
//         else if(localAssetsList[i].datatype!.toInt()==1 &&
//             Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()){
//           totalSpendings+=localAssetsList[i].amount!.toDouble();
//         }
//         if(Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()
//         ){
//           // print(localAssetsList[i].email.toString());
//           total+=localAssetsList[i].amount!.toDouble();
//         }
//         if(Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()
//         ){
//           userAssetsList.add(localAssetsList[i]);
//         }
//       }
//       for(int i=0;i<userAssetsList.length;i++){
//       if(!dateTimeList.contains(DateTime.parse(userAssetsList[i].date.toString()))){
//         dateTimeList.add(DateTime.parse(userAssetsList[i].date.toString()));
//       }
//       }
//       dateTimeList.sort();
//
//       for(int i=dateTimeList.length-1;i>0;i--){
//         if(dateTimeList[i].month==dateTimeList[i-1].month){
//           dateTimeList.removeAt(i);
//           i--;
//         }
//       }
//       print(dateTimeList.length);
//
//       print("The user has ${userAssetsList.length} accounts");
//       dateIndex=dateTimeList.length-1;
//       listCall(dateIndex);
//     });
//     // var parsedDate = '1974-03-20T00:00:00.000';
//     // String formattedDate2 = DateFormat('dd-MM-yyyy').format(parsedDate);
//     // DateTime firstIndexDate = DateTime.parse(localAssetsList[len].date.toString());
//     // String firstIndexformates = DateFormat('yyyy-MM-dd').format(firstIndexDate);
//
//     // print("First Index Date-- $firstIndexformates");
//     // print(localAssetsList[len]);
//     // print(localAssetsList[0].category.toString());
//     // print(localAssetsList[0].date.toString());
//     // print(localAssetsList[0].amount.toString());
//     // print(localAssetsList[0].datatype.toString());
//
//
//     print(dateTimeList);
//     print(localAssetsList[len-1].date);
//     print(total);
//     print(totalIncome);
//     print(totalSpendings);
//
//   }
//   Future listCall(int index) async {
//     setState(() {
//       datedAccountList.clear();
//       for(int i=0;i<userAssetsList.length;i++){
//         // DateTime currentIndex = DateTime.parse(localAssetsList[i].date.toString());
//         // if(localAssetsList[i].date.toString().substring(0,7)==dateList[index].substring(0,7)){
//         if((DateTime.parse(userAssetsList[i].date.toString())).month==dateTimeList[index].month){
//             datedAccountList.add(userAssetsList[i]);
//         }
//       }
//       dateIndex=index;
//       print("This date has ${datedAccountList.length} accounts");
//     });
//   }
//
//
//   @override
//   void initState() {
//     apiCall();
//     // listCall(0);
//     currentTab =1 ;
//     // TODO: implement initState
//
//     super.initState();
//   }
//
//   HomeController homeController = Get.put(HomeController());
//
//
//
//
//   @override
//   @override
//   Widget build(BuildContext context) {
//
//     TextTheme _textTheme = Theme.of(context).textTheme;
//
//
//     return Scaffold(
//
//       appBar: AppBar(
//         elevation: 2.0,
//         toolbarHeight: MediaQuery.of(context).size.width*.0002,
//
//         title: const Text('User name'),
//         centerTitle: false,
//       ),
//       // drawer: MyDrawer(),
//       body: PageStorage(
//         bucket: bucket,
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.fromLTRB(20.0,0.0,20.0,0.0),
//             child: Center(
//               child: Column(
//                 children: <Widget>[
//                   FutureBuilder(
//                       future: controller.getuserData(),
//                       builder: (context, snapshot) {
//                       if(snapshot.hasData) {
//                         UserModel userData = snapshot.data as UserModel;
//                         return
//                           // snapshot.connectionState != ConnectionState.done
//                           //   ? const SpinKitCircle(
//                           //       color: color_prime,
//                           //       size: 50.0,
//                           //     )
//                           //   :
//                           StatefulBuilder(
//                               builder: (BuildContext context, StateSetter setState) {
//                               return Column(
//                               children: [
//                                 spaceHeight(context: context, size: 5),
//                                 Padding(
//                                   padding: EdgeInsets.fromLTRB(10.0,0,5.0,0,),
//                                   child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     crossAxisAlignment: CrossAxisAlignment.center,
//                                     children: <Widget>[
//                                         Text('${userData.fullName}',
//                                           style:  _textTheme.bodyLarge
//                                       ),
//                                       spaceWidth(context: context, size: 1),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           color: AppColors.color_card,
//                                           borderRadius: BorderRadius.circular(10.0),
//                                         ),
//                                         child: IconButton(
//                                             onPressed: () {
//                                               {
//                                                 Navigator.pushNamed(context, RoutesName.pie_chart);
//
//                                               }
//                                             },
//                                             icon: const Icon(Icons.settings,
//                                               color: AppColors.color_btn,
//                                               size: 30.0,
//                                             )),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 spaceHeight(context: context, size: 2),
//                                 Container(
//
//
//                                   width: MediaQuery.of(context).size.width*1,
//                                   height: MediaQuery.of(context).size.width*0.4,
//                                   decoration: GradientEffect(),
//                                   child: Padding(
//                                     padding: EdgeInsets.all(8.0),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       crossAxisAlignment: CrossAxisAlignment.center,
//                                       children: <Widget>[
//                                         Column(
//                                           children:<Widget> [
//                                             Text(
//                                                 'Total Balance of ${userData.fullName}',
//                                               style:
//                                                   _textTheme.headlineSmall
//                                               // TextStyle(
//                                               //   color: color_textw
//                                               // ),
//                                             ),
//                                             spaceHeight(context: context, size: 1),
//                                             Text(
//                                                 '$total\$',
//                                                 style: _textTheme.headlineMedium
//                                             ),
//                                             spaceHeight(context: context, size: 40),
//                                             Row(
//                                               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                                               crossAxisAlignment: CrossAxisAlignment.center,
//                                               children: <Widget>[
//
//                                                 Column(
//                                                   children: [
//
//                                                     Text(
//                                                         'Total Inncome',
//                                                         style:  _textTheme.headlineSmall
//                                                     ),
//                                                     spaceHeight(context: context, size: 5),
//                                                     Text(
//                                                         '$totalIncome\$',
//                                                         style: _textTheme.headlineMedium
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 spaceWidth(context: context, size: 200),
//                                                 Column(
//                                                   children: [
//
//                                                     Text(
//                                                         'Total Spendings',
//                                                         style:  _textTheme.headlineSmall
//                                                     ),
//                                                     spaceHeight(context: context, size: 5),
//                                                     Text(
//                                                         '$totalSpendings\$',
//                                                         style: _textTheme.headlineMedium
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             );
//                           });}
//                           else{ return
//                             StatefulBuilder(
//                             builder: (BuildContext context, StateSetter setState) {
//                             return Column(
//                           children: [
//                             spaceHeight(context: context, size: 5),
//                             Padding(
//                               padding: EdgeInsets.fromLTRB(10.0,0,5.0,0,),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: <Widget>[
//                                   Text('User Name',
//                                       style:  _textTheme.bodyLarge
//                                   ),
//                                   spaceWidth(context: context, size: 1),
//                                   Container(
//                                     decoration: BoxDecoration(
//                                       color: AppColors.color_card,
//                                       borderRadius: BorderRadius.circular(10.0),
//                                     ),
//                                     child: IconButton(
//                                         onPressed: () {
//                                           {
//                                             Navigator.pushNamed(context, RoutesName.pie_chart);
//                                           }
//                                         },
//                                         icon: Icon(Icons.settings,
//                                           color: AppColors.color_btn,
//                                           size: MediaQuery.of(context).size.width*10,
//                                         )),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             spaceHeight(context: context, size: 2),
//                             Container(
//
//
//                               width: MediaQuery.of(context).size.width*1,
//                               height: MediaQuery.of(context).size.width*0.4,
//                               decoration: GradientEffect(),
//                               child: Padding(
//                                 padding: EdgeInsets.all(8.0),
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: <Widget>[
//                                     Column(
//                                       children:<Widget> [
//                                         Text(
//                                             'Total income of ___',
//                                             style:
//                                             _textTheme.headlineSmall
//                                           // TextStyle(
//                                           //   color: color_textw
//                                           // ),
//                                         ),
//                                         spaceHeight(context: context, size: 1),
//                                         Text(
//                                             '____\$',
//                                             style: _textTheme.headlineMedium
//                                         ),
//                                         spaceHeight(context: context, size: 40),
//                                         Row(
//                                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                                           crossAxisAlignment: CrossAxisAlignment.center,
//                                           children: <Widget>[
//
//                                             Column(
//                                               children: [
//
//                                                 Text(
//                                                     'Total income',
//                                                     style:  _textTheme.headlineSmall
//                                                 ),
//                                                 spaceHeight(context: context, size: 5),
//                                                 Text(
//                                                     '____\$',
//                                                     style: _textTheme.headlineMedium
//                                                 ),
//                                               ],
//                                             ),
//                                             spaceWidth(context: context, size: 200),
//                                             Column(
//                                               children: [
//
//                                                 Text(
//                                                     'Total income',
//                                                     style:  _textTheme.headlineSmall
//                                                 ),
//                                                 spaceHeight(context: context, size: 5),
//                                                 Text(
//                                                     '____\$',
//                                                     style: _textTheme.headlineMedium
//                                                 ),
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         );
//                       });}
//                       }),
//                   // userAssetsList.isEmpty
//                   datedAccountList.isEmpty
//                         ? const SpinKitCircle(
//                             color: AppColors.color_prime,
//                             size: 50.0,
//                           )
//                         : StatefulBuilder(
//                 builder: (BuildContext context, StateSetter setState) {
//                   return Column(
//
//                       children: <Widget>[
//                         spaceHeight(context: context, size:20.0 ),
//
//                         Padding(
//                           padding: const EdgeInsets.fromLTRB(10.0,0,10.0,0),
//                           child: Container(
//                             decoration:BoxDecoration(
//                               borderRadius: BorderRadius.circular(10.0),
//                               color: AppColors.color_textw,
//                               border: Border.all(width: 2,color: AppColors.color_prime)
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                               children: <Widget>[
//
//                                 IconButton(onPressed: (){
//                                   if(dateIndex>0){
//                                     dateIndex-=1;
//                                     listCall(dateIndex);
//                                   }
//
//                                 },
//                                   icon: Icon(Icons.arrow_back_ios,
//                                     color: AppColors.color_btn)
//                                 ),
//
//                                 spaceWidth(context: context, size: 20.0),
//                                 Text(
//                                   // DateFormat('dd-MM-yyyy').format(_presentdate),
//                                   // userAssetsList[userAssetsList.length-1].date.toString().substring(0,7),
//                                   DateFormat('yyyy-MM').format(dateTimeList[dateIndex]),
//                                   style: _textTheme.bodyLarge,
//                                 ),
//
//                                 spaceWidth(context: context, size: 20.0),
//                                 IconButton(onPressed: (){
//
//
//                                   if(dateIndex<dateTimeList.length-1){
//                                     dateIndex+=1;
//                                     listCall(dateIndex);
//                                   }
//
//                                 },
//                                     icon: Icon(Icons.arrow_forward_ios,
//                                         color: AppColors.color_btn)
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         spaceHeight(context: context, size: 20.0),
//                         ListView.builder(
//                           physics: BouncingScrollPhysics(),
//                           shrinkWrap: true,
//                             itemCount: datedAccountList.length,
//                             // itemCount: userAssetsList.length,
//                             // itemCount: snapshot.data!.length,
//                             itemBuilder: (context,index) {
//                               return Padding(
//                                 padding: const EdgeInsets.fromLTRB(0.0,8.0,0.0,8.0,),
//                                 child: Container(
//
//                                   decoration: BoxDecoration(
//
//                                       color: AppColors.color_card,
//                                       borderRadius: BorderRadius.circular(10.0)
//                                   ),
//
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(10.0),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                       children: <Widget>[
//                                         Column(
//                                           mainAxisAlignment: MainAxisAlignment.start,
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: <Widget>[
//
//
//                                             index==0?Text(category_data[0],style: _textTheme.bodyLarge,)
//                                                 : Text(category_data[datedAccountList[index].category!.toInt()], style: _textTheme.bodyLarge, ),
//                                            // index==0?Text(category_data[userAssetsList[3].category!.toInt()],style: _textTheme.bodyLarge,)
//                                            //      : Text(category_data[userAssetsList[index].category!.toInt()], style: _textTheme.bodyLarge, ),
//                                             spaceHeight(context: context, size: 25.0),
//                                             Text(
//                                               datedAccountList[index].date.toString().substring(0,10)
//                                               // userAssetsList[index].date.toString().substring(0,10)
//                                               ,
//                                               style: _textTheme.bodyMedium,
//                                             ),
//
//                                           ],
//                                         ),
//                                         Container(
//                                           child: Column(
//                                             mainAxisAlignment: MainAxisAlignment.start,
//                                             crossAxisAlignment: CrossAxisAlignment.end,
//                                             children: <Widget>[
//                                           Text(
//                                               '¥ ${datedAccountList[index].amount.toString()}'
//                                               // '¥ ${userAssetsList[index].amount.toString()}'
//                                             ,
//                                             style: _textTheme.bodyLarge,
//                                           ),
//                                               spaceHeight(context: context, size: 5.0),
//
//                                               CustomGridButton(context: context,
//                                                   text: "More >>",
//                                                   width: 0.15,
//                                                   height: 0.028,
//                                                   onTap: () {
//                                                     // print(userData.email);
//                                                     setState(() {
//                                                       // homeController.index=index;
//                                                       // firstIndexDate=DateTime.parse(userAssetsList[index].date.toString());
//                                                       // homeController.date = DateFormat('yyyy-MM-dd').format(firstIndexDate);
//                                                       // homeController.category=index==0? 0:userAssetsList[index].category!.toInt();
//                                                       // homeController.memo=userAssetsList[index].memo.toString();
//                                                       // homeController.amount=userAssetsList[index].amount!.toInt();
//                                                       homeController.index=index;
//                                                       firstIndexDate=DateTime.parse(datedAccountList[index].date.toString());
//                                                       homeController.date = DateFormat('yyyy-MM-dd').format(firstIndexDate);
//                                                       homeController.category=index==0? 0:datedAccountList[index].category!.toInt();
//                                                       homeController.memo=datedAccountList[index].memo.toString();
//                                                       homeController.amount=datedAccountList[index].amount!.toInt();
//                                                       Navigator.pushNamed(context,RoutesName.details_page);
//                                                     });
//
//                                                   }),
//
//                                             ],
//                                           ),
//                                         ),
//
//                                       ],
//                                     ),
//
//                                   ),
//
//                                 ),
//                               );
//                             },
//
//                           ),
//                       ],
//                   )
//
//           ;
//         },
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
