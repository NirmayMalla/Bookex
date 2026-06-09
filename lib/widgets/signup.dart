import 'dart:async';

import 'package:bookex/main.dart';
import 'package:bookex/model/utils.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Signup extends StatefulWidget {
  final VoidCallback onClickedSignup;

  const Signup({Key? key, required this.onClickedSignup}) : super(key: key);

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneNumberController = TextEditingController();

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
    nameController.dispose();
    phoneNumberController.dispose();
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
          mainAxisSize: MainAxisSize.max,
          children: [
            SizedBox(
              height: 20,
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
                  "Register Here !",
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
            const SizedBox(
              height: 40,
            ),
            TextFormField(
              controller: nameController,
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
                labelText: "Enter Full Name",
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (email) => email == null ? 'Enter Name' : null,
            ),
            const SizedBox(
              height: 20,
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
              controller: phoneNumberController,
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
                labelText: "Enter Phone Number",
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => value != null &&
                      value.length != 10 &&
                      double.tryParse(value) != null
                  ? 'Enter a valid phone Number'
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
                icon: const Icon(Icons.arrow_forward, size: 32),
                label: const Text("Register",
                    style: TextStyle(
                        fontFamily: 'Unbounded', color: Colors.white)),
                onPressed: signUp,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[900])),
            SizedBox(height: 24),
            RichText(
                text: TextSpan(
                    text: 'Already have an account? ',
                    style: const TextStyle(
                      fontFamily: 'Unbounded',
                      color: Colors.white,
                    ),
                    children: [
                  TextSpan(
                      recognizer: TapGestureRecognizer()
                        ..onTap = widget.onClickedSignup,
                      text: "Log in",
                      style: TextStyle(color: Colors.orange[900]))
                ]))
          ],
        ),
      ),
    );
  }

  Future signUp() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      print(e);

      Utils.showSnackBar(e.message);
    }

    final user = FirebaseAuth.instance.currentUser!;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
      {
        "email": emailController.text.trim(),
        "phoneNumber": phoneNumberController.text.trim(),
        "fullName": nameController.text.trim(),
        "owned": [""],
        "wishlist": [""]
      },
    );
  }
}
