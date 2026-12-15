// import 'package:account_book/routes/routes_name.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import '../ReuseableWidget/reusuable_widget.dart';
// import '../utils/Components/login_widgets.dart';
//
//
//
// class Login extends StatefulWidget {
//   const Login({super.key});
//
//   @override
//   State<Login> createState() => _LoginState();
// }
//
// class _LoginState extends State<Login> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passController = TextEditingController();
//
//   void dispose() {
//     // TODO: implement dispose
//     _passController.dispose();
//     _emailController.dispose();
//     super.dispose();
//   }
//   //Theme changing code
//   // Provider.of<object>(context);
//   bool _value = false;
// bool _passwordVisible= false;
//   bool _obscureText = true;
//   void _toggle() {
//     setState(() {
//       _obscureText = !_obscureText;
//       _passwordVisible = !_passwordVisible;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//     TextTheme _textTheme = Theme.of(context).textTheme;
//
//
//     return Scaffold(
//       appBar: AppBar(
//         toolbarHeight: 1.8,
//         // title: const Text('Login page'),
//         centerTitle: true,
//       ),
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
//
//               spaceHeight(context: context, size: 20),
//               // const Image(image: AssetImage('assets/logo.png')
//               logoView(context :context,size :0.5),
//               // ),
//
//               // themeSwitch(context,_value,(){
//               //   setState(() {
//               //       _value=!_value;
//               //   });
//               // }),
//
//               spaceHeight(context: context, size: 20),
//               Text('Welcome back',
//                 style:_textTheme.bodyLarge
//               ),
//               spaceHeight(context: context, size: 100),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('Your email address',
//                       style: const TextTheme().bodyMedium),
//                 ],
//               ),
//               TextFormField(
//                 keyboardType: TextInputType.emailAddress,
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   hintText: 'name@gmail.com',
//                 ),
//               ),
//               spaceHeight(context: context, size: 10),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('Write password',
//                       style: const TextTheme().bodyMedium),
//                 ],
//               ),
//               TextFormField(
//
//                 obscureText: _obscureText,
//                 obscuringCharacter: "*",
//                 keyboardType: TextInputType.visiblePassword,
//                 controller: _passController,
//                 decoration: InputDecoration(
//                   hintText: 'Password',
//                   suffixIcon: IconButton(icon: Icon(
//                       _passwordVisible?Icons.visibility:Icons.visibility_off),
//                     onPressed: _toggle,
//                       // Update the state i.e. toogle the state of passwordVisible variable
//
//                     ),
//                 )
//               ),
//               // PasswordField(controller: _passController,
//               //     passwordVisible: _passwordVisible,
//               //     obscureText: _obscureText, onTap: _toggle),
//               spaceHeight(context: context, size: 20),
//
//               LoginRegButton(context, true,(){
//                 FirebaseAuth.instance.signInWithEmailAndPassword(
//                     email: _emailController.text,
//                     password: _passController.text).then((value) {
//                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                       backgroundColor: Colors.teal,
//                       closeIconColor: Colors.white70,
//                       clipBehavior: Clip.hardEdge,
//                       behavior: SnackBarBehavior.floating,
//                       duration: Duration(seconds: 2),
//                       content:
//                       Text("You are logged in")));
//                   _emailController.text='';
//                   _passController.text='';
//                   Navigator.pushReplacementNamed(context, RoutesName.footer);
//
//                 }).onError((error, stackTrace) {
//                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//                       backgroundColor: Colors.teal,
//                       closeIconColor: Colors.white70,
//                       behavior: SnackBarBehavior.floating,
//                       clipBehavior: Clip.hardEdge,
//                       duration: const Duration(seconds: 2),
//                       content:
//                       Text('Something wrong here: $error')));
//
//                   print("Sign in had $error");
//                 });
//               }),
//               spaceHeight(context: context, size: 0.005),
//               signUpOption(true,context),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   List<Color> colors = [Color(0xFFFFFFFF),Color(0xFFFFFFFF),Color(0xFFFFFFFF)];
//
//
//   // BoxDecoration GradientEffect() {
//   //   return BoxDecoration(
//   //     gradient: LinearGradient(
//   //       colors: colors,
//   //       begin: Alignment.topCenter,
//   //       end: Alignment.bottomCenter,
//   //
//   //     ),
//   //
//   //   );
//   // }
//  }
