import 'package:bookex/main.dart';
import 'package:bookex/pages/authPage.dart';
import 'package:bookex/widgets/updateProfileScreen.dart';
import 'package:bookex/widgets/navigationDrawerWidget.dart';
import 'package:bookex/widgets/updateProfileScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import "package:flutter/material.dart";
import 'package:get/get.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser!;
  String? name = '';
  String? email = '';
  String? phoneNumber = '';

  Future _getDataFromDatabase() async {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get()
        .then((snapshot) async {
      if (snapshot.exists) {
        setState(() {
          name = snapshot.data()!["fullName"];
          email = snapshot.data()!["email"];
          phoneNumber = snapshot.data()!["phoneNumber"];
        });
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getDataFromDatabase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[500],
      drawer: NavigationDrawerWidget(),
      appBar: AppBar(
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontFamily: 'Unbounded',
        ),
        iconTheme: IconThemeData(color: Colors.orange[900]),
        backgroundColor: Colors.grey[900],
        title: const Text("Profile"),
      ),
      body: Center(
        child: Column(
          children: [
            SizedBox(
              height: 20,
            ),
            Container(
              width: double.infinity,
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    size: 100,
                    color: Colors.orange[900],
                  ),
                  Column(
                    children: [
                      Text(
                        "Welcome " + name!,
                        style: TextStyle(
                            fontFamily: 'Unbounded',
                            fontSize: 15,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Column(
                children: [
                  ProfileMenuWidget(title: name!, icon: Icons.face),
                  ProfileMenuWidget(title: email!, icon: Icons.mail),
                  ProfileMenuWidget(title: phoneNumber!, icon: Icons.phone),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => UpdateProfileScreen()));
              },
              child: Text(
                "Edit Profile",
                style: TextStyle(fontFamily: 'Unbounded'),
              ),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.orange[900]),
            ),
            ElevatedButton(
              onPressed: () {
                FirebaseAuth.instance.signOut();
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => MainPage()));
              },
              child: Text(
                "Sign out",
                style: TextStyle(fontFamily: 'Unbounded'),
              ),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.orange[900]),
            )
          ],
        ),
      ),
    );
  }
}

class ProfileMenuWidget extends StatelessWidget {
  const ProfileMenuWidget({
    Key? key,
    required this.title,
    required this.icon,
  }) : super(key: key);
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: Colors.orange.shade900.withOpacity(0.5)),
        child: Icon(icon),
      ),
      title: Text(
        title,
        style: TextStyle(fontFamily: 'Unbounded', fontSize: 16),
      ),
    );
  }
}
