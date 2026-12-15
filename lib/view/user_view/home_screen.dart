import 'dart:convert';
import 'package:account_book/Controllers/profile_controller.dart';
import 'package:account_book/Model/account_api_model/accounts.dart';
import 'package:account_book/Model/user_model.dart';
import 'package:account_book/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Controllers/home_controller.dart';
import '../../Controllers/user_controller.dart';
import '../../repository/auth.dart';
import '../../res/appUrl.dart';
import '../../res/catagory_list.dart';
import '../../res/gradient_colors.dart';
import '../../utils/Components/user_profile_widgets.dart';
import '../../utils/utils.dart';
import 'package:http/http.dart' as http;


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = Get.put(ProfileController());


  final PageStorageBucket bucket = PageStorageBucket();

  int currentTab =1 ;

  //date time
  // final TextEditingController _dateController = TextEditingController();
  String firstIndexFormat='';
  DateTime firstIndexDate=DateTime.now();


  UserController userController = Get.put(UserController());

  int len=0;
  double totalIncome=0;
  double total=0;

  double totalSpending=0;
  List<Accounts> localAssetsList = [];
  List<Accounts> userAssetsList = [];
  List<Accounts> datedAccountList = [];
  List<String> dateList = [];
  List<DateTime> dateTimeList = [];
  int dateIndex=0;

  Future apiCall() async {
    http.Response response;
    response = await http.get(
        Uri.parse(AppUrl().apiUrl2));

    final List<dynamic> jsonData = json.decode(response.body);
    List<Accounts> localAssets =
    jsonData.map((json) => Accounts.fromJson(json)).toList();
    // print(response.body);
    // print(localAssetsList[0].date);
    setState(() {
      localAssetsList = localAssets;
      // localAssetsList.single.date=localAssetsList.single.date?.substring(0,10);
      len  = localAssetsList.length;
      firstIndexDate=DateTime.parse(localAssetsList[0].date.toString());
      firstIndexFormat = DateFormat('yyyy-MM').format(firstIndexDate);

      // print(Auth().currentUser?.email);
      for(int i=0;i<len;i++){
        // DateTime currentIndex = DateTime.parse(localAssetsList[i].date.toString());
        if(localAssetsList[i].datatype!.toInt()==0 &&
            Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()){
          totalIncome+=localAssetsList[i].amount!.toDouble();
        }
        else if(localAssetsList[i].datatype!.toInt()==1 &&
            Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()){
          totalSpending+=localAssetsList[i].amount!.toDouble();
        }
        if(Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()
        ){
          // print(localAssetsList[i].email.toString());
          total+=localAssetsList[i].amount!.toDouble();
        }
        if(Auth().currentUser?.email.toString()==localAssetsList[i].email.toString()
        ){
          userAssetsList.add(localAssetsList[i]);
        }
      }
      for(int i=0;i<userAssetsList.length;i++){
      if(!dateTimeList.contains(DateTime.parse(userAssetsList[i].date.toString()))){
        dateTimeList.add(DateTime.parse(userAssetsList[i].date.toString()));
      }
      }
      dateTimeList.sort();

      for(int i=dateTimeList.length-1;i>0;i--){
        if(dateTimeList[i].month==dateTimeList[i-1].month){
          dateTimeList.removeAt(i);
          i--;
        }
      }
      print(dateTimeList.length);

      print("The user has ${userAssetsList.length} accounts");
      dateIndex=dateTimeList.length-1;
      listSort(dateIndex);
    });
    // var parsedDate = '1974-03-20T00:00:00.000';
    // String formattedDate2 = DateFormat('dd-MM-yyyy').format(parsedDate);
    // DateTime firstIndexDate = DateTime.parse(localAssetsList[len].date.toString());
    // String firstIndexformates = DateFormat('yyyy-MM-dd').format(firstIndexDate);

    // print("First Index Date-- $firstIndexformates");
    // print(localAssetsList[len]);
    // print(localAssetsList[0].category.toString());
    // print(localAssetsList[0].date.toString());
    // print(localAssetsList[0].amount.toString());
    // print(localAssetsList[0].datatype.toString());

    //
    // print(dateTimeList);
    // print(localAssetsList[len-1].date);
    // print(total);
    // print(totalIncome);
    // print(totalSpendings);

  }
  Future listSort(int index) async {
    setState(() {
      datedAccountList.clear();
      for(int i=0;i<userAssetsList.length;i++){
        // DateTime currentIndex = DateTime.parse(localAssetsList[i].date.toString());
        // if(localAssetsList[i].date.toString().substring(0,7)==dateList[index].substring(0,7)){
        if((DateTime.parse(userAssetsList[i].date.toString())).month==dateTimeList[index].month){
            datedAccountList.add(userAssetsList[i]);
        }
      }
      dateIndex=index;
      print("This date has ${datedAccountList.length} accounts");
    });
  }


  @override
  void initState() {
    apiCall();
    currentTab =1 ;
    // TODO: implement initState

    super.initState();
  }

  HomeController homeController = Get.put(HomeController());




  @override
  @override
  Widget build(BuildContext context) {

    TextTheme textTheme = Theme.of(context).textTheme;


    return Scaffold(

      appBar: AppBar(
        elevation: 2.0,
        toolbarHeight: MediaQuery.of(context).size.width*.0002,

        title: const Text('User name'),
        centerTitle: false,
      ),
      // drawer: MyDrawer(),
      body: PageStorage(
        bucket: bucket,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.0,0.0,20.0,0.0),
            child: Center(
              child: Column(
                children: <Widget>[
                  FutureBuilder(
                      future: controller.getuserData(),
                      builder: (context, snapshot) {
                      if(snapshot.hasData) {
                        UserModel userData = snapshot.data as UserModel;
                        return
                          StatefulBuilder(
                              builder: (BuildContext context, StateSetter setState) {
                              return Column(
                              children: [
                                spaceHeight(context: context, size: 5),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(10.0,0,5.0,0,),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: <Widget>[
                                        Text('${userData.fullName}',
                                          style:  textTheme.bodyLarge
                                      ),
                                      spaceWidth(context: context, size: 1),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.colorCard,
                                          borderRadius: BorderRadius.circular(10.0),
                                        ),
                                        child: IconButton(
                                            onPressed: () {
                                              {
                                                Navigator.pushNamed(context, RoutesName.pie_chart);

                                              }
                                            },
                                            icon: const Icon(Icons.settings,
                                              color: AppColors.colorBtn,
                                              size: 30.0,
                                            )),
                                      ),
                                    ],
                                  ),
                                ),
                                spaceHeight(context: context, size: 2),
                                Container(


                                  width: MediaQuery.of(context).size.width*1,
                                  height: MediaQuery.of(context).size.width*0.4,
                                  decoration: gradientEffect(),
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: <Widget>[
                                        Column(
                                          children:<Widget> [
                                            Text(
                                                'Total Balance of ${userData.fullName}',
                                              style:
                                                  textTheme.headlineSmall

                                            ),
                                            spaceHeight(context: context, size: 1),
                                            Text(
                                                '$total\$',
                                                style: textTheme.headlineMedium
                                            ),
                                            spaceHeight(context: context, size: 40),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: <Widget>[

                                                Column(
                                                  children: [

                                                    Text(
                                                        'Total Inncome',
                                                        style:  textTheme.headlineSmall
                                                    ),
                                                    spaceHeight(context: context, size: 5),
                                                    Text(
                                                        '$totalIncome\$',
                                                        style: textTheme.headlineMedium
                                                    ),
                                                  ],
                                                ),
                                                spaceWidth(context: context, size: 200),
                                                Column(
                                                  children: [

                                                    Text(
                                                        'Total Spendings',
                                                        style:  textTheme.headlineSmall
                                                    ),
                                                    spaceHeight(context: context, size: 5),
                                                    Text(
                                                        '$totalSpending\$',
                                                        style: textTheme.headlineMedium
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          });}
                          else{ return
                            StatefulBuilder(
                            builder: (BuildContext context, StateSetter setState) {
                            return Column(
                          children: [
                            spaceHeight(context: context, size: 5),
                            Padding(
                              padding: EdgeInsets.fromLTRB(10.0,0,5.0,0,),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Text('User Name',
                                      style:  textTheme.bodyLarge
                                  ),
                                  spaceWidth(context: context, size: 1),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.colorCard,
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    child: IconButton(
                                        onPressed: () {
                                          {
                                            Navigator.pushNamed(context, RoutesName.pie_chart);
                                          }
                                        },
                                        icon: Icon(Icons.settings,
                                          color: AppColors.colorBtn,
                                          size: MediaQuery.of(context).size.width*10,
                                        )),
                                  ),
                                ],
                              ),
                            ),
                            spaceHeight(context: context, size: 2),
                            Container(


                              width: MediaQuery.of(context).size.width*1,
                              height: MediaQuery.of(context).size.width*0.4,
                              decoration: gradientEffect(),
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: <Widget>[
                                    Column(
                                      children:<Widget> [
                                        Text(
                                            'Total income of ___',
                                            style:
                                            textTheme.headlineSmall
                                          // TextStyle(
                                          //   color: color_textw
                                          // ),
                                        ),
                                        spaceHeight(context: context, size: 1),
                                        Text(
                                            '____\$',
                                            style: textTheme.headlineMedium
                                        ),
                                        spaceHeight(context: context, size: 40),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: <Widget>[

                                            Column(
                                              children: [

                                                Text(
                                                    'Total income',
                                                    style:  textTheme.headlineSmall
                                                ),
                                                spaceHeight(context: context, size: 5),
                                                Text(
                                                    '____\$',
                                                    style: textTheme.headlineMedium
                                                ),
                                              ],
                                            ),
                                            spaceWidth(context: context, size: 200),
                                            Column(
                                              children: [

                                                Text(
                                                    'Total income',
                                                    style:  textTheme.headlineSmall
                                                ),
                                                spaceHeight(context: context, size: 5),
                                                Text(
                                                    '____\$',
                                                    style: textTheme.headlineMedium
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      });}
                      }),
                  // userAssetsList.isEmpty
                  datedAccountList.isEmpty
                        ? const SpinKitCircle(
                            color: AppColors.colorPrime,
                            size: 50.0,
                          )
                        : StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Column(

                      children: <Widget>[
                        spaceHeight(context: context, size:20.0 ),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(10.0,0,10.0,0),
                          child: Container(
                            decoration:BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                              color: AppColors.colorTextW,
                              border: Border.all(width: 2,color: AppColors.colorPrime)
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[

                                IconButton(onPressed: (){
                                  if(dateIndex>0){
                                    dateIndex-=1;
                                    listSort(dateIndex);
                                  }

                                },
                                  icon: Icon(Icons.arrow_back_ios,
                                    color: AppColors.colorBtn)
                                ),

                                spaceWidth(context: context, size: 20.0),
                                Text(
                                  // DateFormat('dd-MM-yyyy').format(_presentdate),
                                  // userAssetsList[userAssetsList.length-1].date.toString().substring(0,7),
                                  DateFormat('yyyy-MM').format(dateTimeList[dateIndex]),
                                  style: textTheme.bodyLarge,
                                ),

                                spaceWidth(context: context, size: 20.0),
                                IconButton(onPressed: (){


                                  if(dateIndex<dateTimeList.length-1){
                                    dateIndex+=1;
                                    listSort(dateIndex);
                                  }

                                },
                                    icon: Icon(Icons.arrow_forward_ios,
                                        color: AppColors.colorBtn)
                                ),
                              ],
                            ),
                          ),
                        ),

                        spaceHeight(context: context, size: 20.0),
                        ListView.builder(
                          physics: BouncingScrollPhysics(),
                          shrinkWrap: true,
                            itemCount: datedAccountList.length,
                            // itemCount: userAssetsList.length,
                            // itemCount: snapshot.data!.length,
                            itemBuilder: (context,index) {
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(0.0,8.0,0.0,8.0,),
                                child: Container(

                                  decoration: BoxDecoration(

                                      color: AppColors.colorCard,
                                      borderRadius: BorderRadius.circular(10.0)
                                  ),

                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[


                                            index==0?Text(category_data[0],style: textTheme.bodyLarge,)
                                                : Text(category_data[datedAccountList[index].category!.toInt()], style: textTheme.bodyLarge, ),
                                           // index==0?Text(category_data[userAssetsList[3].category!.toInt()],style: _textTheme.bodyLarge,)
                                           //      : Text(category_data[userAssetsList[index].category!.toInt()], style: _textTheme.bodyLarge, ),
                                            spaceHeight(context: context, size: 25.0),
                                            Text(
                                              datedAccountList[index].date.toString().substring(0,10)
                                              // userAssetsList[index].date.toString().substring(0,10)
                                              ,
                                              style: textTheme.bodyMedium,
                                            ),

                                          ],
                                        ),
                                        Container(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: <Widget>[
                                          Text(
                                              '¥ ${datedAccountList[index].amount.toString()}'
                                              // '¥ ${userAssetsList[index].amount.toString()}'
                                            ,
                                            style: textTheme.bodyLarge,
                                          ),
                                              spaceHeight(context: context, size: 5.0),

                                              CustomGridButton(context: context,
                                                  text: "More >>",
                                                  width: 0.15,
                                                  height: 0.028,
                                                  onTap: () {
                                                    // print(userData.email);
                                                    setState(() {
                                                      // homeController.index=index;
                                                      // firstIndexDate=DateTime.parse(userAssetsList[index].date.toString());
                                                      // homeController.date = DateFormat('yyyy-MM-dd').format(firstIndexDate);
                                                      // homeController.category=index==0? 0:userAssetsList[index].category!.toInt();
                                                      // homeController.memo=userAssetsList[index].memo.toString();
                                                      // homeController.amount=userAssetsList[index].amount!.toInt();
                                                      // homeController.index=index;
                                                      firstIndexDate=DateTime.parse(datedAccountList[index].date.toString());
                                                      homeController.date = DateFormat('yyyy-MM-dd').format(firstIndexDate);
                                                      homeController.category=index==0? 0:datedAccountList[index].category!.toInt();
                                                      homeController.datatype=index==0? 0:datedAccountList[index].datatype!.toInt();
                                                      homeController.memo=datedAccountList[index].memo.toString();
                                                      homeController.amount=datedAccountList[index].amount!.toInt();
                                                      Navigator.pushNamed(context,RoutesName.details_page);
                                                    });

                                                  }),

                                            ],
                                          ),
                                        ),

                                      ],
                                    ),

                                  ),

                                ),
                              );
                            },

                          ),
                      ],
                  )

          ;
        },
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
