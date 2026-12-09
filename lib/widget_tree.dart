import 'package:flutter/material.dart';
import 'package:vault_quest/repository/auth.dart';
import 'package:vault_quest/utils/Components/appBase.dart';
import 'package:vault_quest/view/auth_view/login.dart';

class WidgetTree extends StatefulWidget {
  const WidgetTree({super.key});

  @override
  State<WidgetTree> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Auth().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const Footer();
        } else {
          return const Login();
        }
      },
    );
  }
}
