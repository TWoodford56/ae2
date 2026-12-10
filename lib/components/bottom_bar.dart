import 'package:flutter/material.dart';

// Route names for the admin tabs.
abstract final class AdminRoutes {
  static const home = '/admin/home';
  static const tasks = '/admin';
  static const calendar = '/admin/calendar';
}

class BottomBar extends StatelessWidget {
  final int currentIndex;

  //the routes for each tab, in tab order
  final List<String> _routes;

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

      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month),
          label: 'Calendar',
        ),
      ],

      onTap: (index) {
        // tapping the tab you're already on does nothing
        if (index == currentIndex) return;
        // replacement instead of push so the back button doesn't pile up tabs
        Navigator.pushReplacementNamed(context, _routes[index]);
      },
    );
  }
}
