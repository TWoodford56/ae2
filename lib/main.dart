import 'package:ae2/Pages/calendar.dart';
import 'package:ae2/Pages/login_page.dart';
import 'package:ae2/Pages/tasks_screen.dart';
import 'package:ae2/Pages/home_screen.dart';
import 'package:ae2/providers/task_provider.dart';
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
      title: 'Task App',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      initialRoute: '/',
      routes: {
        '/home': ((context) => home()),
        '/tasks': ((context) => tasks()),
        '/calendar': ((context) => calendar()),
      },
      home: LoginPage(),
    );
  }
}
