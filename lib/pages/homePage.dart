import 'package:bookex/widgets/owned.dart';
import 'package:bookex/widgets/wishlist.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/navigationDrawerWidget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
 
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        drawer: NavigationDrawerWidget(),
        appBar: AppBar(
          titleTextStyle: const TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded',
          ),
          iconTheme: IconThemeData(color: Colors.orange[900]),
          backgroundColor: Colors.grey[900],
          bottom: TabBar(
            labelStyle: const TextStyle(
              fontFamily: 'Unbounded',
            ),
            indicatorColor: Colors.orange[900],
            indicatorWeight: 4,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            // labelColor: Colors.black,
            // unselectedLabelColor: Colors.white,
            tabs: const [
              Tab(
                icon: Icon(Icons.bookmark_add),
                text: "wishlist",
              ),
              Tab(
                icon: Icon(Icons.book),
                text: "owned",
              )
            ],
          ),
          title: const Text("Home Page"),
        ),
        body: TabBarView(children: [const Wishlist(), const Owned()]),
      ),
    );
  }
}
