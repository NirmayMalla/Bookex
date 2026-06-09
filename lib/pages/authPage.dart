import 'package:bookex/widgets/login.dart';
import 'package:bookex/widgets/signup.dart';
import 'package:flutter/material.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    return isLogin
        ? Login(
            onClickedSignup: toggle,
          )
        : Signup(onClickedSignup: toggle);
  }

  void toggle() => setState(() => isLogin = !isLogin);
}
