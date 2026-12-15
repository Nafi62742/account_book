// import 'package:account_book/ReuseableWidget/reusuable_widget.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
//
// import '../utils/utils.dart';
//
// class MyDrawer extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         // Important: Remove any padding from the ListView.
//         padding: EdgeInsets.zero,
//         children: [
//           DrawerHeader(
//             decoration: BoxDecoration(
//               color: Colors.blueGrey,
//             ),
//             child: logoView(context: context, size: 0.2),
//             // Text('Drawer Header'),
//           ),
//           ListTile(
//             leading: Icon(
//               Icons.home,
//             ),
//             title: const Text('Home'),
//             onTap: () {
//               Navigator.pushReplacementNamed(context, '/home');
//               // Timer(Duration(seconds: 1),()=>Navigator.pushReplacementNamed(context, '/home', arguments: {'time':timeNow}));
//             },
//           ),
//           ListTile(
//             leading: Icon(
//               Icons.people,
//             ),
//             title: const Text('My Profile'),
//             onTap: () {
//               Navigator.pushNamed(context, '/my_profile');
//               // Timer(Duration(seconds: 1),()=>Navigator.pushReplacementNamed(context, '/home', arguments: {'time':timeNow}));
//             },
//           ),
//           ListTile(
//             leading: Icon(
//               Icons.logout,
//               size: 20,
//             ),
//             title: const Text('Sign out'),
//             iconColor: Colors.white,
//             onTap: () {
//               FirebaseAuth.instance.signOut().then((value) {
//                 print('Signed out');
//                 Navigator.pushReplacementNamed(context, '/login');
//                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                     backgroundColor: Colors.teal,
//                     closeIconColor: Colors.white70,
//                     clipBehavior: Clip.hardEdge,
//                     duration: Duration(seconds: 2),
//                     content: Text("You are signed out")));
//               });
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }