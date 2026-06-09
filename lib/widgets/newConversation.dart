import 'package:bubble/bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NewConversationScreen extends StatelessWidget {
  final String from, to, convoID;
  const NewConversationScreen(
      {required this.from, required this.to, required this.convoID});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            titleTextStyle: const TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded',
            ),
            iconTheme: IconThemeData(color: Colors.orange[900]),
            backgroundColor: Colors.grey[900],
            title: Text(to)),
        body: Container(
            color: Colors.grey[500],
            child: ChatScreen(from: from, to: to, convoID: convoID)));
  }
}

class ChatScreen extends StatefulWidget {
  final String from, to, convoID;
  const ChatScreen(
      {required this.from, required this.to, required this.convoID});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late String from, to, convoID;
  final textEditingController = TextEditingController();
  @override
  void initState() {
    super.initState();
    from = widget.from;
    convoID = widget.convoID;
    to = widget.to;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [buildMessages(), buildInput()],
    );
  }

  Widget buildMessages() {
    return Flexible(
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('messages')
            .doc(convoID)
            .collection("chats")
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasData) {
            final listMessage = snapshot.data!.docs;
            print(listMessage[0]["content"]);
            return ListView.builder(
              padding: const EdgeInsets.all(10.0),
              itemBuilder: (BuildContext context, int index) =>
                  buildItem(index, listMessage[index]),
              itemCount: listMessage.length,
              reverse: true,
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }

  Widget buildItem(int index, DocumentSnapshot document) {
    if (document['from'] == from) {
      print("lies");
      // Right (my message)
      return Row(
        children: <Widget>[
          // Text
          Container(
              margin: EdgeInsets.symmetric(vertical: 5),
              child: Bubble(
                  color: Colors.grey[900],
                  elevation: 0,
                  padding: const BubbleEdges.all(10.0),
                  nip: BubbleNip.rightTop,
                  child: Text(document['content'],
                      style: TextStyle(color: Colors.white))),
              width: 200)
        ],
        mainAxisAlignment: MainAxisAlignment.end,
      );
    } else {
      print("truth");
      // Left (peer message)
      return Container(
        margin: EdgeInsets.symmetric(vertical: 5),
        child: Column(
          children: <Widget>[
            Row(children: <Widget>[
              Container(
                child: Bubble(
                    color: Colors.black,
                    elevation: 0,
                    padding: const BubbleEdges.all(10.0),
                    nip: BubbleNip.leftTop,
                    child: Text(document['content'],
                        style: TextStyle(color: Colors.white))),
                width: 200.0,
                margin: const EdgeInsets.only(left: 10.0),
              )
            ])
          ],
          crossAxisAlignment: CrossAxisAlignment.start,
        ),
      );
    }
  }

  Widget buildInput() {
    return Container(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            children: <Widget>[
              // Edit text
              Flexible(
                child: Container(
                  child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: TextField(
                        autofocus: true,
                        maxLines: 5,
                        controller: textEditingController,
                        decoration: const InputDecoration.collapsed(
                          hintText: 'Type your message...',
                        ),
                      )),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.send, size: 25),
                  onPressed: () => onSendMessage(textEditingController.text),
                ),
              ),
            ],
          ),
        ),
        width: double.infinity,
        height: 100.0);
  }

  Future<void> onSendMessage(String text) async {
    textEditingController.text = "";
    await FirebaseFirestore.instance
        .collection("messages")
        .doc(convoID)
        .collection("chats")
        .add({
      "content": text,
      "from": from,
      "to": to,
      "timestamp": FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance.collection("messages").doc(convoID).set({
      "lastMessage": {
        "content": text,
        "emailFrom": from,
        "emailTo": to,
        "timestamp": FieldValue.serverTimestamp(),
      }
    }, SetOptions(merge: true));
  }
}
