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

// start here, provider wraps everything so any screen can read the tasks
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
      // colours all come from app_colours so the theme stays in one place
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColours.seed,
          primary: AppColours.primary,
          onPrimary: AppColours.surface,
        ),

        scaffoldBackgroundColor: AppColours.background,

        appBarTheme: const AppBarThemeData(
          backgroundColor: AppColours.primary,
          foregroundColor: AppColours.surface,
          surfaceTintColor: AppColours.transparent,
        ),

        cardTheme: const CardThemeData(
          color: AppColours.surface,
          elevation: 0,
          surfaceTintColor: AppColours.transparent,
        ),

        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColours.surface,
          selectedItemColor: AppColours.navSelected,
          unselectedItemColor: AppColours.navUnselected,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColours.primary,
          foregroundColor: AppColours.surface,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColours.primary,
            foregroundColor: AppColours.surface,
          ),
        ),

        inputDecorationTheme: const InputDecorationThemeData(
          filled: true,
          fillColor: AppColours.surface,
          border: OutlineInputBorder(),
        ),
      ),
      // named routes are for after login, they get pushed from the login page
      initialRoute: '/',
      routes: {
        '/home': ((context) => home()),
        AdminRoutes.home: ((context) => const AdminHomePage()),
        AdminRoutes.tasks: ((context) => const AdminClassesPage()),
        AdminRoutes.calendar: ((context) => const AdminCalendarPage()),
        '/tasks': ((context) => tasks()),
        '/calendar': ((context) => calendar()),
      },
      // '/' isn't in the routes map so this is what loads first
      home: LoginPage(),
    );
  }
}
