// import 'dart:convert';
// import 'package:account_book/ReuseableWidget/reusuable_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:http/http.dart' as http;
//
// import '../Model/account_api_model/accounts.dart';
// import '../repository/auth.dart';
// import '../res/catagory_list.dart';
// import '../res/gradient_colors.dart';
//
// class Details_Chart extends StatefulWidget {
//   const Details_Chart({super.key});
//
//   @override
//   State<Details_Chart> createState() => _Details_ChartState();
// }
//
// class _Details_ChartState extends State<Details_Chart>
//     with TickerProviderStateMixin {
//
//
//  var incomeMap = <String, double>{
//    "Data": 0,
//
//  }; var spendingMap = <String, double>{
//    "Data": 0,
//
//  }; var assetsMap = <String, double>{
//    "Data": 0,
//
//  };
//
//   final legendLabels = <String, dynamic>{
//     "Flutter": "Flutter legend",
//     "React": "React legend",
//     "Xamarin": "Xamarin legend",
//     "Ionic": "Ionic legend",
//   };
//
//   final colorList = <Color>[
//     const Color(0xfffdcb6e),
//     const Color(0xff0984e3),
//     const Color(0xff910c0c),
//     const Color(0xff6c5ce7),
//     const Color(0xffe17055),
//
//   ];
//
//   final gradientList = <List<Color>>[
//     [
//       const Color.fromRGBO(223, 250, 92, 1),
//       const Color.fromRGBO(129, 250, 112, 1),
//     ],
//     [
//       const Color.fromRGBO(129, 182, 205, 1),
//       const Color.fromRGBO(91, 253, 199, 1),
//     ],
//     [
//       const Color.fromRGBO(175, 63, 62, 1.0),
//       const Color.fromRGBO(254, 154, 92, 1),
//     ]
//   ];
//
//   DateTime firstIndexDate=DateTime.now();
//
//   // List<int> type=[0,0,0,0,0,0,0];
//
//
//   String firstIndexFormat='2023-11-20';
//   int len  = 0;
//   List<Accounts> localAssetsList = [];
//   List<Accounts> cat1List = [];
//   List<Accounts> cat2List = [];
//   List<Accounts> cat3List = [];
//  List<Accounts> userAssetsList = [];
//   List<DateTime> DateTimeFound = [];
//  List<Accounts> datedAccountList = [];
//  List<String> dateList = [];
//  List<DateTime> dateTimeList = [];
//  int dateIndex=0;
//
//
//
//  Future apiCall() async {
//     http.Response response;
//     response = await http.get(
//         Uri.parse(apiUrl2));
//
//     final List<dynamic> jsonData = json.decode(response.body);
//     List<Accounts> localAssets =
//     jsonData.map((json) => Accounts.fromJson(json)).toList();
//     setState(() {
//       localAssetsList = localAssets;
//       len  = localAssetsList.length-1;
//       // firstIndexDate=DateTime.parse(localAssetsList[0].date.toString());
//       // firstIndexFormat = DateFormat('yyyy-MM').format(firstIndexDate);
//       incomeMap.remove('Data');
//       spendingMap.remove('Data');
//       assetsMap.remove('Data');
//       for(int i=0;i<len;i++){
//         if(Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()
//         ){
//           userAssetsList.add(localAssetsList[i]);
//         }
//       }
//
//       for(int i=0;i<userAssetsList.length;i++){
//         if(!dateTimeList.contains(DateTime.parse(userAssetsList[i].date.toString()))){
//           dateTimeList.add(DateTime.parse(userAssetsList[i].date.toString()));
//         }
//       }
//       dateTimeList.sort();
//       for(int i=dateTimeList.length-1;i>0;i--){
//         if(dateTimeList[i].month==dateTimeList[i-1].month){
//           dateTimeList.removeAt(i);
//           i--;
//         }
//       }
//
//       for(int i=0;i<userAssetsList.length;i++){
//         if(userAssetsList[i].datatype==0){
//           cat1List.add(userAssetsList[i]);
//           String temp1= i==0?category_data[0]
//               :category_data[userAssetsList[i].category!.toInt()];
//           double mapValue1 =userAssetsList[i].amount!.toDouble();
//           incomeMap.containsKey(temp1)?incomeMap[temp1]= incomeMap[temp1]!.toDouble()+mapValue1
//               :incomeMap[temp1]=mapValue1
//           ;
//
//         }
//         else if(userAssetsList[i].datatype==1){
//           cat2List.add(userAssetsList[i]);
//           String temp2= i==0?category_data[0]
//               :category_data[userAssetsList[i].category!.toInt()];
//           double mapValue2 =userAssetsList[i].amount!.toDouble();
//           spendingMap.containsKey(temp2)?spendingMap[temp2]= spendingMap[temp2]!.toDouble()+mapValue2
//               :spendingMap[temp2]=mapValue2
//           ;
//         }
//         else if(userAssetsList[i].datatype==2){
//           cat3List.add(localAssetsList[i]);
//           String temp3= i==0?category_data[0]
//               :category_data[userAssetsList[i].category!.toInt()];
//           double mapValue3 =userAssetsList[i].amount!.toDouble();
//           assetsMap.containsKey(temp3)?assetsMap[temp3]= assetsMap[temp3]!.toDouble()+mapValue3
//               :assetsMap[temp3]=mapValue3;
//         }
//       }
//       dateIndex=dateTimeList.length-1;
//       listCall(dateIndex);
//
//     });
//
//   }
//  Future listCall(int index) async {
//    setState(() {
//      datedAccountList.clear();
//      for(int i=0;i<userAssetsList.length;i++){
//        if((DateTime.parse(userAssetsList[i].date.toString())).month==dateTimeList[index].month){
//          datedAccountList.add(userAssetsList[i]);
//        }
//      }
//      dateIndex=index;
//      print("This date has ${datedAccountList.length} accounts");
//    });
//  }
// @override
//   void initState() {
//     // TODO: implement initState
//   apiCall();
//   super.initState();
//   }
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     TabController tb = TabController(length: 3, vsync: this);
//     TextTheme _textTheme = Theme.of(context).textTheme;
//
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//           elevation: 0.0,
//           title: Text("Details",
//           style: _textTheme.bodyLarge,),
//         leading: IconButton(icon: const Icon(Icons.arrow_back,
//         color: AppColors.color_prime),
//         onPressed: (){
//           Navigator.pop(context);
//         },
//         ),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: <Widget>[
//           Padding(
//             padding: const EdgeInsets.fromLTRB(10.0,0,10.0,0),
//             child: Container(
//               decoration:BoxDecoration(
//                   borderRadius: BorderRadius.circular(10.0),
//                   color: AppColors.color_textw,
//                   border: Border.all(width: 2,color: AppColors.color_prime)
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: <Widget>[
//
//                   IconButton(onPressed: (){
//                     if(dateIndex>0){
//                       dateIndex-=1;
//                       listCall(dateIndex);
//                     }
//
//                   },
//                       icon: Icon(Icons.arrow_back_ios,
//                           color: AppColors.color_btn)
//                   ),
//
//                   spaceWidth(context: context, size: 20.0),
//                   Text(
//                     DateFormat('yyyy-MM').format(dateTimeList[dateIndex]),
//                     style: _textTheme.bodyLarge,
//                   ),
//
//                   spaceWidth(context: context, size: 20.0),
//                   IconButton(onPressed: (){
//                     if(dateIndex<dateTimeList.length-1){
//                       dateIndex+=1;
//                       listCall(dateIndex);
//                     }
//                   },
//                       icon: const Icon(Icons.arrow_forward_ios,
//                           color: AppColors.color_btn)
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Card(
//             shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12)),
//             elevation: 5,
//             child: Container(
//               decoration: BoxDecoration(
//                   color: AppColors.color_card, borderRadius: BorderRadius.circular(12)),
//               child: TabBar(
//                 labelColor: AppColors.color_textw,
//                 unselectedLabelColor: AppColors.color_textb,
//                 indicator: ButtonGradient(),
//                   controller: tb,
//                   isScrollable: false,
//                   labelPadding: EdgeInsets.symmetric(horizontal: 30),
//                   tabs: const [
//                       Tab(child: Text("Income"
//                       ,style: TextStyle(
//                           fontSize: 16
//                         ),
//                       ),
//                       ),
//                       Tab(child: Text("Spending"
//                       ,style: TextStyle(
//                             fontSize: 16
//                         ),
//                       ),),
//                       Tab(child: Text("Assets"
//                       ,style: TextStyle(
//                             fontSize: 16
//                         ),
//                       ),),
//                   ]),
//             ),
//           ),
//
//             Expanded(child: TabBarView(
//             controller: tb,
//             children: <Widget>[
//                 Center(
//                       child:
//                       PieCustom(context: context, index: 0, map: incomeMap,colorList: colorList)
//                     ),
//               Center(
//                       child:
//                       PieCustom(context: context,index: 1,map: spendingMap,colorList: colorList),
//                     ),
//               Center(
//
//                       child: PieCustom(context: context,index: 2,map: assetsMap,colorList: colorList),
//
//                     ),
//               ]
//             )
//             ),
//          spaceHeight(context: context, size: 20),
//           Expanded(child: TabBarView(
//             controller: tb,
//             children: <Widget>[
//
//
//               // ListView.builder(
//               //   physics: BouncingScrollPhysics(),
//               //   // shrinkWrap: true,
//               //   itemCount: cat1List.length,
//               //   itemBuilder: (context,index){
//               //     return Card(
//               //       margin: EdgeInsets.symmetric(
//               //           horizontal: MediaQuery.of(context).size.width*0.08,
//               //       vertical:MediaQuery.of(context).size.height*0.01 ),
//               //       child: ListTile(
//               //         leading: Container(
//               //           width: 15,
//               //           height: 15,
//               //           decoration: BoxDecoration(
//               //             shape: BoxShape.circle,
//               //             color: index==0? colorList[cat1List[3].category!.toInt()]:
//               //           colorList[cat1List[index].category!.toInt()],
//               //           ),
//               //         ),
//               //         title: index==0?Text(category_data[0],style: _textTheme.bodyMedium,)
//               //             : Text(category_data[cat1List[index].category!.toInt()], style: _textTheme.bodyMedium, ),
//               //         trailing: Text(cat1List[index].amount.toString(),
//               //         style: _textTheme.bodyMedium,),
//               //       )
//               //     );
//               //   },
//               //
//               // ),
//               ListView.builder(
//                 physics: BouncingScrollPhysics(),
//                 // shrinkWrap: true,
//                 itemCount: datedAccountList.length,
//                 itemBuilder: (context,index){
//                   return Card(
//                     margin: EdgeInsets.symmetric(
//                         horizontal: MediaQuery.of(context).size.width*0.08,
//                     vertical:MediaQuery.of(context).size.height*0.01 ),
//                     child: ListTile(
//                       leading: Container(
//                         width: 15,
//                         height: 15,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: index==0? colorList[0]:
//                         colorList[datedAccountList[index].category!.toInt()],
//                         ),
//                       ),
//                       title: index==0?Text(category_data[0],style: _textTheme.bodyMedium,)
//                           : Text(category_data[datedAccountList[index].category!.toInt()], style: _textTheme.bodyMedium, ),
//                       trailing: Text(datedAccountList[index].amount.toString(),
//                       style: _textTheme.bodyMedium,),
//                     )
//                   );
//                 },
//
//               ),
//               ListView.builder(
//                 physics: BouncingScrollPhysics(),
//                 shrinkWrap: true,
//                 itemCount: cat2List.length,
//                 itemBuilder: (context,index){
//                   return Card(
//                     margin: EdgeInsets.symmetric(
//                         horizontal: MediaQuery.of(context).size.width*0.08,
//                     vertical:MediaQuery.of(context).size.height*0.01 ),
//                     child: ListTile(
//                       leading: Container(
//                         width: 15,
//                         height: 15,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: colorList[cat2List[index].category!.toInt()],
//                         ),
//                       ),
//                       // leading: Icon(Icons.access_alarm),
//                       title: Text(category_data[cat2List[index].category!.toInt()]),
//                       trailing: Text(cat2List[index].amount.toString(),
//                         style: _textTheme.bodyMedium,),
//
//                     ),
//
//                   );
//                 },
//
//               ),
//               ListView.builder(
//                 physics: BouncingScrollPhysics(),
//                 shrinkWrap: true,
//                 itemCount: cat3List.length,
//                 itemBuilder: (context,index){
//                   return Card(
//                     margin: EdgeInsets.symmetric(
//                         horizontal: MediaQuery.of(context).size.width*0.08,
//                     vertical:MediaQuery.of(context).size.height*0.01 ),
//                     child: ListTile(
//                           leading: Container(
//                                 width: 15,
//                                 height: 15,
//                             decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color:
//                             colorList[cat3List[index].category!.toInt()],
//                             ),
//                           ),
//                       title: Text(category_data[cat3List[index].category!.toInt()]),
//                       trailing: Text(cat3List[index].amount.toString(),
//                         style: _textTheme.bodyMedium,),
//                     ),
//
//                   );
//                 },
//
//               ),
//             ],
//
//           )),
//           spaceHeight(context: context, size: 20),
//           // Center(
//           //   child: PieChart(
//           //     dataMap: dataMap,
//           //     chartRadius: MediaQuery.of(context).size.width * 0.6,
//           //     chartLegendSpacing: 10,
//           //   ),
//           // ),
//         ],
//       ),
//     );
//   }
//
// }
