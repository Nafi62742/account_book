
import 'package:account_book/pages/login.dart';
import 'package:account_book/utils/Components/appBase.dart';
import 'package:account_book/view/auth_view/login.dart';
import 'package:flutter/material.dart';

import 'repository/auth.dart';



class WidgetTree extends StatefulWidget {
  const WidgetTree({Key? key}) : super(key: key);

  @override
  _WidgetTreeState createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print('This is Widget tree');
  }


  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: Auth().authStateChanges,
        builder: (context, snapshot){
          if(snapshot.hasData){
            return const Footer();
          }
          else{
            return const Login();
          }
        })
    ;
  }



  // @override
  // Widget build(BuildContext context) {
  //   return Footer();
  // }


}


