import 'package:bookex/widgets/navigationDrawerWidget.dart';
import 'package:bookex/widgets/newConversation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import "package:flutter/material.dart";

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  final user = FirebaseAuth.instance.currentUser!;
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
        title: const Text("Chats"),
      ),
      body: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("messages")
              .where("users", arrayContains: user.email)
              .snapshots(),
          builder: (context, snapshots) {
            if (snapshots.hasData) {
              final messages = snapshots.data!.docs;
              return ListView.separated(
                itemCount: messages.length,
                itemBuilder: ((context, index) => InkWell(
                      onTap: () => createConversation(context, messages[index]),
                      child: Container(
                        width: double.infinity,
                        color: Colors.grey[600],
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Icon(
                                  Icons.person,
                                  color: Colors.orange[900],
                                ),
                                Text(
                                  messages[index]["users"][0] == user.email!
                                      ? messages[index]["users"][1]
                                      : messages[index]["users"][0],
                                  style: TextStyle(fontFamily: 'Unbounded'),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Row(
                              children: [
                                Text(messages[index]["lastMessage"]
                                            ["emailFrom"] ==
                                        user.email
                                    ? "me :"
                                    : ""),
                                Text(messages[index]["lastMessage"]["content"])
                              ],
                            )
                          ],
                        ),
                      ),
                    )),
                separatorBuilder: (context, index) => Divider(
                  thickness: 5,
                ),
              );
            } else
              return Container();
          }),
    );
  }

  String getConversationId(String from, String to) {
    return from.hashCode <= to.hashCode ? from + "_" + to : to + "_" + from;
  }

  void createConversation(BuildContext context, message) {
    final from = user.email!;
    final to =
        message["users"][0] == from ? message["users"][1] : message["users"][0];

    String convoID = getConversationId(from, to);
    print(convoID);

    Navigator.of(context).push(MaterialPageRoute(
        builder: (BuildContext context) =>
            NewConversationScreen(from: from, to: to, convoID: convoID)));
  }
}
