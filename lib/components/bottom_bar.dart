import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/material.dart';

// Route names for the admin tabs.
abstract final class AdminRoutes {
  static const home = '/admin/home';
  static const tasks = '/admin';
  static const calendar = '/admin/calendar';
}

//create an easily referecned bottom bar widget
class BottomBar extends StatelessWidget {
  //store the current index/which page the user is on
  final int currentIndex;

  //the routes for each tab, in tab order
  final List<String> _routes;

  //constructor for students
  const BottomBar({super.key, required this.currentIndex})
    : _routes = const ['/home', '/tasks', '/calendar'];

  //constructor for admins: same tabs, admin pages
  const BottomBar.admin({super.key, required this.currentIndex})
    : _routes = const [
        AdminRoutes.home,
        AdminRoutes.tasks,
        AdminRoutes.calendar,
      ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      //use colour to have a visual queue of which tab you are on
      selectedItemColor: AppColours.navSelected,
      unselectedItemColor: AppColours.navUnselected,
      items: const <BottomNavigationBarItem>[
        //3 possible tabs with icons
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.save), label: 'Tasks'),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month),
          label: 'Calendar',
        ),
      ],
      onTap: (index) {
        //when tapped switch to relevant page
        if (index == currentIndex) return;
        Navigator.pushReplacementNamed(context, _routes[index]);
      },
    );
  }
}
