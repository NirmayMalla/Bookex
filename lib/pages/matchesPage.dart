import 'package:bookex/services/database.dart';
import 'package:bookex/widgets/matches.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:bookex/widgets/navigationDrawerWidget.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  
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
        title: const Text("Matches"),
      ),
      body: Matches(),
    );
  }
}
