import 'dart:async';

import 'package:bookex/main.dart';
import 'package:bookex/model/utils.dart';
import 'package:bookex/pages/profilePage.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UpdateProfileScreen extends StatefulWidget {
  UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  TextEditingController fullNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey[500],
        appBar: AppBar(
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded',
          ),
          iconTheme: IconThemeData(color: Colors.orange[900]),
          backgroundColor: Colors.grey[900],
          title: const Text("Edit Profile"),
        ),
        body: Container(
          height: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          color: Colors.grey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  controller: fullNameController,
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
                ElevatedButton(
                  onPressed: editProfile,
                  child: Text(
                    "Save Changes",
                    style: TextStyle(fontFamily: 'Unbounded'),
                  ),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[900]),
                )
              ],
            ),
          ),
        ));
  }

  Future editProfile() async {
    final user = FirebaseAuth.instance.currentUser!;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      "phoneNumber": phoneNumberController.text.trim(),
      "fullName": fullNameController.text.trim(),
    }, SetOptions(merge: true));
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => ProfilePage()));
  }
}
