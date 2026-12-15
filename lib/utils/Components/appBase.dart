
import 'package:account_book/pages/home_page.dart';
import 'package:flutter/material.dart';

import '../../pages/add_data.dart';
import '../../pages/my_profile.dart';
import '../../res/gradient_colors.dart';
import '../../view/auth_view/add_data.dart';
import '../../view/user_view/home_screen.dart';
import '../../view/user_view/my_profile.dart';

class Footer extends StatefulWidget {
  const Footer({Key? key}) : super(key: key);
  @override
  _FooterState createState() => _FooterState();
}

class _FooterState extends State<Footer> {


  int currentTab = 1;
  final List<Widget> screens = [
    const Add_data(),
    const HomePage(),
    const MyProfile(),

  ];
  PageStorageBucket bucket = PageStorageBucket();
  Widget currentScreen = HomePage();



  @override
  Widget build(BuildContext context) {

    final bool keyboardIsOpen = MediaQuery.of(context).viewInsets.bottom != 0;
    return Scaffold(

      body: PageStorage(
        bucket: bucket,
        child: currentScreen,
      ),
      floatingActionButton: Visibility(
        visible: !keyboardIsOpen,
        child: FloatingActionButton.large(

          focusElevation: 2.0,
          child: Icon(Icons.add_rounded,
            color: currentTab==0?AppColors.colorTextW: AppColors.colorTextW,
            size: MediaQuery.of(context).size.height*0.06,
          ),
          onPressed: (){
            setState(() {
              currentScreen = Add_data();
              currentTab =0 ;
            });
          },

        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,


      bottomNavigationBar: BottomAppBar(
        shape: CircularNotchedRectangle(),
        notchMargin: 10,
        child: Container(
          height: MediaQuery.of(context).size.height*0.08,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MaterialButton(
                    minWidth: MediaQuery.of(context).size.width*0.05,
                    onPressed: (){
                      setState(() {
                        currentScreen = HomePage();
                        currentTab =1 ;
                        // Navigator.pushNamed(context, '/profile');
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.dashboard,
                          color: currentTab==1?AppColors.colorBtn : Colors.grey,
                          size: MediaQuery.of(context).size.height*0.03,
                        ),
                        Text(
                          'Menu',
                          style: TextStyle(
                              color: currentTab==1?AppColors.colorBtn : Colors.grey
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  MaterialButton(
                    minWidth: MediaQuery.of(context).size.width*0.05,
                    onPressed: (){
                      setState(() {
                        currentScreen = MyProfile();
                        currentTab =2 ;
                        // Navigator.pushNamed(context, '/dashboard');
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person,
                          color: currentTab==2?AppColors.colorBtn: Colors.grey,
                          size: MediaQuery.of(context).size.height*0.03,

                        ),
                        Text(
                          'Profile',
                          style: TextStyle(
                              color: currentTab==2?AppColors.colorBtn : Colors.grey
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),

    );
  }
}
