import 'package:bookex/widgets/navigationDrawerWidget.dart';
import 'package:bookex/widgets/notifications.dart';
import "package:flutter/material.dart";

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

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
        title: const Text("Notifications"),
      ),
      body: Notifications(),
    );
  }
}
