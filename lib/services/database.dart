import 'package:bookex/model/book.dart';
import 'package:bookex/model/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class database {
  static Future addOrUpdateWithId(
      String collection, String documentId, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance
        .collection(collection)
        .doc(documentId)
        .update(data);
  }

  static Future createMatch(String uid) async {
    DocumentReference ref =
        FirebaseFirestore.instance.collection('users').doc(uid);

    final document = await ref.get();
    final List<dynamic> userWish, userOwned;
    userWish = document["wishlist"];
    userOwned = document["owned"];
    print(userOwned);
    print(userWish);

    final matches = [];
    await FirebaseFirestore.instance
        .collection("users")
        .where("owned", arrayContainsAny: userWish)
        .get()
        .then((value) {
      value.docs.toSet().forEach((element) {
        final owned = element.data()["owned"].toSet();
        final wish = element.data()['wishlist'].toSet();
        final email = element.data()["email"];

        print(email);
        final matchWish = userWish.toSet().intersection(owned);
        final matchOwned = userOwned.toSet().intersection(wish);
        print(matchOwned);
        print(matchWish);

        matches.add({
          "email": email,
          "wish": matchWish.toList(),
          "owned": matchOwned.toList(),
        });
        // if (matchWish.isNotEmpty && matchOwned.isNotEmpty) {
        //   ref.collection("matches").doc(email).set({
        //     "wish": matchWish,
        //     "owned": matchOwned,
        //   }, SetOptions(merge: true));
        // }
      });
    });

    var batch = FirebaseFirestore.instance.batch();

    matches.forEach((element) {
      var docRef = ref.collection("matches").doc(element["email"]);
      batch.set(docRef, element);
    });

    batch.commit();
  }
}
