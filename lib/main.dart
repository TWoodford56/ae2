import 'package:ae2/Pages/admin_calendar_page.dart';
import 'package:ae2/Pages/admin_classes_page.dart';
import 'package:ae2/Pages/admin_home_page.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/Pages/calendar.dart';
import 'package:ae2/Pages/login_page.dart';
import 'package:ae2/Pages/tasks_screen.dart';
import 'package:ae2/Pages/home_screen.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//reference: to run
//flutter pub add provider
//flutter pub add http
//flutter pub add table_calendar

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TaskProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tutorly',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: AppColours.seed)),
      initialRoute: '/',
      routes: {
        '/home': ((context) => home()),
        AdminRoutes.home: ((context) => const AdminHomePage()),
        AdminRoutes.tasks: ((context) => const AdminClassesPage()),
        AdminRoutes.calendar: ((context) => const AdminCalendarPage()),
        '/tasks': ((context) => tasks()),
        '/calendar': ((context) => calendar()),
      },
      home: LoginPage(),
    );
  }
}
