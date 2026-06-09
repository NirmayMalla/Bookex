import 'dart:async';

import 'package:bookex/main.dart';
import 'package:bookex/model/utils.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  final VoidCallback onClickedSignup;

  const Login({Key? key, required this.onClickedSignup}) : super(key: key);

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is removed from the widget tree.
    // This also removes the _printLatestValue listener.
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      color: Colors.grey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 80,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icon.png',
                  width: 50,
                ),
                SizedBox(
                  width: 15,
                ),
                const Text(
                  "Welcome Back!",
                  style: TextStyle(
                    fontFamily: 'Unbounded',
                    fontSize: 25,
                  ),
                )
              ],
            ),
            const SizedBox(
              height: 40,
            ),
            TextFormField(
              controller: emailController,
              cursorColor: Colors.orange[900],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                filled: true,
                floatingLabelStyle: TextStyle(
                    fontFamily: 'Unbounded', color: Colors.orange[900]),
                fillColor: Colors.grey[700],
                labelStyle: const TextStyle(
                  fontFamily: 'Unbounded',
                  color: Colors.white,
                  fontSize: 10,
                ),
                labelText: "Enter email",
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (email) =>
                  email != null && !EmailValidator.validate(email)
                      ? 'Enter a valid email'
                      : null,
            ),
            const SizedBox(
              height: 20,
            ),
            TextFormField(
              controller: passwordController,
              cursorColor: Colors.orange[900],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                filled: true,
                floatingLabelStyle: TextStyle(
                    fontFamily: 'Unbounded', color: Colors.orange[900]),
                fillColor: Colors.grey[700],
                labelStyle: const TextStyle(
                  fontFamily: 'Unbounded',
                  color: Colors.white,
                  fontSize: 10,
                ),
                labelText: "Enter password",
              ),
              obscureText: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: ((value) => value != null && value.length < 6
                  ? "Enter min 6 characters"
                  : null),
            ),
            ElevatedButton.icon(
                icon: const Icon(Icons.lock_open, size: 32),
                label: const Text("Sign in",
                    style: TextStyle(
                        fontFamily: 'Unbounded', color: Colors.white)),
                onPressed: signIn,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[900])),
            SizedBox(height: 24),
            RichText(
                text: TextSpan(
                    text: 'No account? ',
                    style: const TextStyle(
                      fontFamily: 'Unbounded',
                      color: Colors.white,
                    ),
                    children: [
                  TextSpan(
                      recognizer: TapGestureRecognizer()
                        ..onTap = widget.onClickedSignup,
                      text: "Register Here",
                      style: TextStyle(color: Colors.orange[900]))
                ]))
          ],
        ),
      ),
    );
  }

  Future signIn() async {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
              child: CircularProgressIndicator(),
            ));
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      Utils.showSnackBar("Invalid email id or password");
      print(e);
    }

    navigatorKey.currentState!.popUntil((route) => route.isFirst);
  }
}
