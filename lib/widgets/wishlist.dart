import 'package:bookex/model/utils.dart';
import 'package:bookex/services/database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';

class Wishlist extends StatefulWidget {
  const Wishlist({super.key});

  @override
  State<Wishlist> createState() => _WishlistState();
}

class _WishlistState extends State<Wishlist> {
  final user = FirebaseAuth.instance.currentUser!;

  final List<String> books = [];
  // (FirebaseFirestore.instance.collection('books').doc().get())
  //     .docs
  //     .map((doc) => doc["bookName"])
  //     .toList();

  final bookNameController = TextEditingController();
  final authorNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Container(
      color: Colors.grey[500],
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, AsyncSnapshot<DocumentSnapshot> snapshot) {
              if (snapshot.hasData) {
                DocumentSnapshot document = snapshot.data!;
                List<dynamic> snap;

                snap = document.get("wishlist");

                return Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.vertical,
                    itemCount: snap.length,
                    itemBuilder: (context, index) => Container(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.orange[900],
                      ),
                      height: 50,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              snap[index],
                              style: TextStyle(
                                  color: Colors.white, fontFamily: 'Unbounded'),
                            ),
                          ),
                          IconButton(
                              splashRadius: 10,
                              onPressed: () => onDeleteBook(snap[index]),
                              style: ButtonStyle(
                                overlayColor:
                                    MaterialStateProperty.resolveWith<Color?>(
                                        (Set<MaterialState> states) {
                                  if (states.contains(MaterialState.hovered))
                                    return Colors.orange[900]!
                                        .withOpacity(0.1); //<-- SEE HERE
                                  return null;
                                }),
                              ),
                              icon: const Icon(
                                Icons.delete,
                                size: 15,
                                color: Colors.white,
                              ))
                        ],
                      ),
                    ),
                    separatorBuilder: (BuildContext context, int index) =>
                        const Divider(
                      thickness: 0,
                    ),
                  ),
                );
              } else {
                return const SizedBox();
              }
            },
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    TextFormField(
                      controller: bookNameController,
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
                        labelText: "Book Name",
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      controller: authorNameController,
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
                        labelText: "Author Name",
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 10,
              ),
              ElevatedButton.icon(
                icon: Icon(
                  Icons.add,
                  color: Colors.white,
                ),
                label: Text("add",
                    style: TextStyle(
                      fontFamily: 'Unbounded',
                      color: Colors.white,
                      fontSize: 10,
                    )),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                ),
                onPressed: addBook,
              )
            ],
          )
        ],
      )
      //   SizedBox(
      //     height: 20,
      //   ),
      //   Row(
      //     children: [
      //       Expanded(
      //         child: TextFormField(
      //             controller: bookNameController,
      //             cursorColor: Colors.orange[900],
      //             textInputAction: TextInputAction.next,
      //             decoration: InputDecoration(
      //               filled: true,
      //               floatingLabelStyle: TextStyle(
      //                   fontFamily: 'Unbounded', color: Colors.orange[900]),
      //               fillColor: Colors.grey[700],
      //               labelStyle: const TextStyle(
      //                 fontFamily: 'Unbounded',
      //                 color: Colors.white,
      //                 fontSize: 10,
      //               ),
      //               labelText: "Book Name",
      //             ),
      //             autovalidateMode: AutovalidateMode.onUserInteraction,
      //             validator: (value) =>
      //                 value == null ? "Enter valid Name" : null),
      //       ),
      //       SizedBox(
      //         width: 10,
      //       ),
      //       ElevatedButton.icon(
      //         icon: Icon(
      //           Icons.add,
      //           color: Colors.white,
      //         ),
      //         label: Text("add",
      //             style: TextStyle(
      //               fontFamily: 'Unbounded',
      //               color: Colors.white,
      //               fontSize: 10,
      //             )),
      //         style: ElevatedButton.styleFrom(
      //           backgroundColor: Colors.black,
      //         ),
      //         onPressed: addBook,
      //       )
      //     ],
      //   )
      // ],
      ,
    );
  }

  Future<void> onDeleteBook(String name) async {
    bool delete = false;
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text('Delete "${name}" ?'),
              content: const Text('This will remove corresponding matches'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context, 'Cancel'),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    delete = true;
                    Navigator.pop(context, 'OK');
                  },
                  child: const Text('OK'),
                ),
              ],
            ));

    if (delete) {
      FirebaseFirestore.instance.collection("users").doc(user.uid).update({
        "wishlist": FieldValue.arrayRemove([name.toLowerCase()])
      }).then((value) {
        database.createMatch(user.uid);
        Utils.showSnackBar("Book Deleted!");
      });
    }
  }

  Future<void> addBook() async {
    if (bookNameController.text.trim() == "" ||
        authorNameController.text.trim() == "") {
      Utils.showSnackBar("Enter All details");
      return;
    }
    String bookName = bookNameController.text.trim().toLowerCase();
    String authorName = authorNameController.text.trim();

    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      "wishlist": FieldValue.arrayUnion([bookName])
    });

    await FirebaseFirestore.instance
        .collection("books")
        .doc(bookName.toLowerCase())
        .get()
        .then((value) {
      if (value.data() == null) {
        FirebaseFirestore.instance
            .collection("books")
            .doc(bookName.toLowerCase())
            .set({"bookName": bookName, "authorName": authorName}).then(
                (value) {
          database.createMatch(user.uid);
          Utils.showSnackBar("Book Added !");
        });
      }
    });
  }
}
