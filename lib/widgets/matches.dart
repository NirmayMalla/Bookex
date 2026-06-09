import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Matches extends StatefulWidget {
  const Matches({super.key});

  @override
  State<Matches> createState() => _MatchesState();
}

class _MatchesState extends State<Matches> {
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
              .collection('matches')
              .snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (snapshot.hasData) {
              final List<dynamic> matches = snapshot.data!.docs
                  .map((e) => {
                        "email": e["email"],
                        "owned": e["owned"],
                        "wish": e["wish"],
                      })
                  .toList();

              return ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 10),
                            Row(
                              children: [
                                SizedBox(
                                  width: 10,
                                ),
                                Icon(
                                  Icons.person,
                                  color: Colors.orange[900],
                                  size: 40,
                                ),
                                Text(
                                  " : ${matches[index]["email"]}",
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontFamily: "Unbounded",
                                      color: Colors.white),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: Colors.orange[900],
                                  borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Column(
                                    children: [
                                      Center(
                                          child: Text("Owned :",
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  fontFamily: "Unbounded",
                                                  color: Colors.grey[900]))),
                                      Column(children: [
                                        for (var v in matches[index]["owned"])
                                          Column(
                                            children: [
                                              SizedBox(
                                                height: 5,
                                              ),
                                              Text(
                                                v.toString(),
                                                style: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ],
                                          )
                                      ])
                                    ],
                                  ),
                                  Icon(
                                    Icons.swap_horiz,
                                    size: 30,
                                    color: Colors.white,
                                  ),
                                  Column(
                                    children: [
                                      Center(
                                          child: Text("Wish :",
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  fontFamily: "Unbounded",
                                                  color: Colors.grey[900]))),
                                      Column(children: [
                                        for (var v in matches[index]["wish"])
                                          Column(
                                            children: [
                                              SizedBox(
                                                height: 5,
                                              ),
                                              Text(
                                                v.toString(),
                                                style: TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ],
                                          )
                                      ])
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                              ),
                              onPressed: () => {notify(matches[index])},
                              child: Center(
                                child: Text(
                                  "Notify !",
                                  style: TextStyle(
                                    color: Colors.grey[900],
                                    fontFamily: 'Unbounded',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      )
                    ],
                  );
                },
              );
            } else
              return Container();
          }),
    );
  }

  Future<void> notify(match) async {
    final ref = await FirebaseFirestore.instance
        .collection("users")
        .where('email', isEqualTo: match["email"])
        .get();
    final id = ref.docs[0].id;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('notifications')
        .doc(user.email)
        .set({
      "email": user.email,
      "owned": match["owned"],
      "wish": match["wish"],
      "request": true,
    }, SetOptions(merge: true));

    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text('Notification sent !'),
              content: Text("waiting for reply from ${match["email"]}"),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, 'OK');
                  },
                  child: const Text('OK'),
                ),
              ],
            ));
  }
}
