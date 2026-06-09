import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  final user = FirebaseAuth.instance.currentUser!;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 20,
        horizontal: 20,
      ),
      child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('notifications')
              .snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (snapshot.hasData) {
              final List<dynamic> matches = snapshot.data!.docs
                  .map((e) => {
                        "email": e["email"],
                        "owned": e["owned"],
                        "wish": e["wish"],
                        "request": e["request"],
                      })
                  .toList();

              return ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Exchange with :",
                          style: TextStyle(
                              fontSize: 15,
                              fontFamily: "Unbounded",
                              color: Colors.white),
                        ),
                        Text(
                          "${matches[index]["email"]}",
                          style: TextStyle(
                              fontSize: 15,
                              fontFamily: "Unbounded",
                              color: Colors.orange[900]),
                        ),
                        SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                onPressed: () => onAccept(matches[index]),
                                child: const Center(
                                  child: Text(
                                    "Accept Request!",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Unbounded',
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () => onDeny(matches[index]),
                                child: const Center(
                                  child: Text(
                                    "Deny!!",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Unbounded',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            } else
              return Container();
          }),
    );
  }

  Future<void> onAccept(match) async {
    await FirebaseFirestore.instance
        .collection("messages")
        .doc(getConversationId(user.email!, match["email"]))
        .set({
      "users": [user.email!, match["email"]],
      "lastMessage": {
        "content": "Request Accepted!",
        "timestamp": FieldValue.serverTimestamp(),
        "emailFrom": user.email!,
        "emailTo": match["email"]
      }
    }).then((value) => FirebaseFirestore.instance
                .collection("messages")
                .doc(getConversationId(user.email!, match["email"]))
                .collection("chats")
                .add({
              "content": "Request Accepted!",
              "timestamp": FieldValue.serverTimestamp(),
              "from": user.email!,
              "to": match["email"]
            }));

    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text('Chat added!'),
              content: Text("you can now text ${match["email"]}"),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, 'OK');
                  },
                  child: const Text('OK'),
                ),
              ],
            ));
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("notifications")
        .doc(match["email"])
        .delete();
  }

  Future<void> onDeny(match) async {
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text('Notification Denied'),
              content: Text("will be removed"),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, 'OK');
                  },
                  child: const Text('OK'),
                ),
              ],
            ));
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("notifications")
        .doc(match["email"])
        .delete();
  }

  String getConversationId(String from, String to) {
    return from.hashCode <= to.hashCode ? from + "_" + to : to + "_" + from;
  }
}
