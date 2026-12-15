import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vault_quest/l10n/app_localizations.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';

import 'package:vault_quest/features/auth/controllers/signin_controller.dart';
import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/app/routes/routes_name.dart';
import 'package:vault_quest/features/auth/widgets/login_widgets.dart';
import 'package:vault_quest/core/utils/utils.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  SignInController signInController = Get.put(SignInController());
  FocusNode emailFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _passController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  //Theme changing code
  // Provider.of<object>(context);
  bool _passwordVisible = false;
  bool _obscureText = true;
  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
      _passwordVisible = !_passwordVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 1.8,
        // title: const Text('Login page'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30.0, 8.0, 30.0, 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              spaceHeight(context: context, size: 20),
              // const Image(image: AssetImage('assets/logo.png')
              logoView(context: context, size: 0.5),
              // ),

              // themeSwitch(context,_value,(){
              //   setState(() {
              //       _value=!_value;
              //   });
              // }),
              spaceHeight(context: context, size: 20),
              Text('Welcome back', style: textTheme.bodyLarge),
              spaceHeight(context: context, size: 100),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your email address',
                    style: const TextTheme().bodyMedium,
                  ),
                ],
              ),
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                controller: signInController.emailController,
                focusNode: emailFocusNode,
                decoration: const InputDecoration(hintText: 'name@gmail.com'),
                onFieldSubmitted: (value) {
                  Utils.fieldFocusChange(
                    context,
                    emailFocusNode,
                    passwordFocusNode,
                  );
                },
              ),
              spaceHeight(context: context, size: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Write password', style: const TextTheme().bodyMedium),
                ],
              ),
              TextFormField(
                focusNode: passwordFocusNode,
                obscureText: _obscureText,
                obscuringCharacter: "*",
                keyboardType: TextInputType.visiblePassword,
                controller: _passController,

                decoration: InputDecoration(
                  hintText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: _toggle,

                    // Update the state i.e. toogle the state of passwordVisible variable
                  ),
                ),
              ),
              // PasswordField(controller: _passController,
              //     passwordVisible: _passwordVisible,
              //     obscureText: _obscureText, onTap: _toggle),
              spaceHeight(context: context, size: 20),

              loginRegButton(context, true, ()
              // {
              {
                if (signInController.emailController.text.isEmpty) {
                  Utils.flushBarErrorMessage(
                    AppLocalizations.of(context)!.enterEmailAlert,
                    Icons.error,
                    AppColors.snackBarBad,
                    context,
                  );
                  // } else if (signInController.phoneTextController.length != 10 || !RegExp(r'^\d+$').hasMatch(signInController.phoneTextController)) {
                }
                // else if (!RegExp(r'^\d+$').hasMatch(signInController.emailTextController)) {
                // Utils.flushBarErrorMessage(AppLocalizations.of(context)!.enterValidPhoneNumber, Icons.error, Colors.red, context);
                // }
                else if (_passController.text.isEmpty) {
                  Utils.flushBarErrorMessage(
                    AppLocalizations.of(context)!.enterPassword,
                    Icons.error,
                    AppColors.snackBarBad,
                    context,
                  );
                } else if (_passController.text.length < 6) {
                  Utils.flushBarErrorMessage(
                    AppLocalizations.of(context)!.sixDigitPassword,
                    Icons.error,
                    AppColors.snackBarBad,
                    context,
                  );
                } else {
                  Auth()
                      .signInWithEmailAndPass(
                        email: signInController.emailController.text.trim(),
                        pass: _passController.text,
                      )
                      .then((value) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.teal,
                            closeIconColor: Colors.white70,
                            clipBehavior: Clip.hardEdge,
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                            content: Text("You are logged in"),
                          ),
                        );
                        signInController.emailController.text = '';
                        _passController.text = '';
                        Navigator.pushReplacementNamed(
                          context,
                          RoutesName.footer,
                        );
                      })
                      .onError((error, stackTrace) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.teal,
                            closeIconColor: Colors.white70,
                            behavior: SnackBarBehavior.floating,
                            clipBehavior: Clip.hardEdge,
                            duration: const Duration(seconds: 2),
                            content: Text('Something wrong here: $error'),
                          ),
                        );
                      });
                }
              }),
              spaceHeight(context: context, size: 0.005),
              signUpOption(true, context),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> colors = [
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
    Color(0xFFFFFFFF),
  ];

  // BoxDecoration GradientEffect() {
  //   return BoxDecoration(
  //     gradient: LinearGradient(
  //       colors: colors,
  //       begin: Alignment.topCenter,
  //       end: Alignment.bottomCenter,
  //
  //     ),
  //
  //   );
  // }
}
