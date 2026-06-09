import 'dart:ui';

import 'package:bookex/model/drawerItem.dart';
import 'package:bookex/pages/chatsPage.dart';
import 'package:bookex/pages/homePage.dart';
import 'package:bookex/pages/matchesPage.dart';
import 'package:bookex/pages/notificationsPage.dart';
import 'package:bookex/pages/profilePage.dart';
import 'package:bookex/provider/navigationProvider.dart';
import 'package:bookex/services/database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

class NavigationDrawerWidget extends StatelessWidget {
  NavigationDrawerWidget({super.key});
  final padding = EdgeInsets.symmetric(horizontal: 20);
  final user = FirebaseAuth.instance.currentUser!;
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NavigationProvider>(context);
    final isCollapsed = provider.isCollapsed;
    return Container(
      width: isCollapsed
          ? MediaQuery.of(context).size.width * 0.2
          : MediaQuery.of(context).size.width * 0.65,
      child: Drawer(
        child: Container(
          color: Colors.black87,
          child: Column(children: [
            Container(
                padding: EdgeInsets.symmetric(vertical: 20),
                width: double.infinity,
                color: Colors.black,
                child: buildHeader(isCollapsed)),
            buildList(
              isCollapsed: isCollapsed,
              items: const [
                DrawerItem(title: "Profile", icon: Icons.person),
                DrawerItem(title: "Home", icon: Icons.home),
                DrawerItem(title: "Matches", icon: Icons.handshake),
                DrawerItem(title: "Notification", icon: Icons.notifications),
                DrawerItem(title: "Chats", icon: Icons.chat)
              ],
            ),
            const Spacer(),
            buildCollapseIcon(context, isCollapsed),
            const SizedBox(
              height: 12,
            )
          ]),
        ),
      ),
    );
  }

  Widget buildList({
    required bool isCollapsed,
    required List items,
    int indexOffset = 0,
  }) =>
      ListView.separated(
        padding: isCollapsed ? EdgeInsets.zero : padding,
        shrinkWrap: true,
        primary: false,
        itemCount: items.length,
        separatorBuilder: (context, index) => SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = items[index];

          return buildMenuItem(
            isCollapsed: isCollapsed,
            title: item.title,
            icon: item.icon,
            onClicked: () => selectItem(context, indexOffset + index),
          );
        },
      );

  Widget buildMenuItem({
    required bool isCollapsed,
    required String title,
    required IconData icon,
    VoidCallback? onClicked,
  }) {
    final color = Colors.white;
    final leading = Icon(icon, color: color);
    return Material(
      color: Colors.transparent,
      child: isCollapsed
          ? ListTile(
              title: leading,
              onTap: onClicked,
            )
          : ListTile(
              leading: leading,
              title: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Unbounded',
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              onTap: onClicked,
            ),
    );
  }

  void selectItem(BuildContext context, int index) {
    final navigateTo = (page) => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => page,
        ));

    Navigator.of(context).pop();

    switch (index) {
      case 0:
        navigateTo(ProfilePage());
        break;
      case 1:
        navigateTo(HomePage());
        break;
      case 2:
        database.createMatch(user.uid);
        navigateTo(MatchesPage());
        break;
      case 3:
        navigateTo(NotificationsPage());
        break;
      case 4:
        navigateTo(ChatsPage());
        break;
    }
  }

  Widget buildCollapseIcon(BuildContext context, bool isCollapsed) {
    final double size = 52;
    final icon = isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios;
    final alignment = isCollapsed ? Alignment.center : Alignment.centerRight;
    final margin = isCollapsed ? null : EdgeInsets.only(right: 16);
    final width = isCollapsed ? double.infinity : size;

    return Container(
      alignment: alignment,
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          child: Container(
            width: width,
            height: size,
            child: Icon(icon, color: Colors.white),
          ),
          onTap: () {
            final provider =
                Provider.of<NavigationProvider>(context, listen: false);

            provider.toggleIsCollapsed();
          },
        ),
      ),
    );
  }

  Widget buildHeader(bool isCollapsed) => isCollapsed
      ? Image.asset(
          'assets/icon.png',
          height: 48,
          color: Colors.white,
        )
      : Row(
          children: [
            const SizedBox(
              width: 24,
            ),
            Image.asset(
              "assets/icon.png",
              width: 48,
              color: Colors.white,
            ),
            const SizedBox(width: 16),
            const Text(
              'BookEx',
              style: TextStyle(
                fontFamily: 'Unbounded',
                fontSize: 32,
                color: Colors.white,
              ),
            )
          ],
        );
}
