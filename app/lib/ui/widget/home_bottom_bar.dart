import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({Key? key, required this.navigationShell})
    : super(key: key ?? const ValueKey<String>('ScaffoldWithNavBar'));

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.secondaryBackgroundColor,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: AppText.bottom_nav_label_1,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: AppText.bottom_nav_label_2,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: AppText.bottom_nav_label_3,
          ),
        ],
        currentIndex: navigationShell.currentIndex,
        selectedItemColor: AppColors.primaryIconColor,
        unselectedItemColor: Colors.white70,
        onTap: (int index) => navigationShell.goBranch(index),
      ),
    );
  }
}
