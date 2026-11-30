import 'package:ae2/Pages/favourite.dart';
import 'package:ae2/Pages/tasks.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//reference: to run
//flutter pub add provider
//flutter pub add http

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
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task App',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      initialRoute: '/',
      routes: {
        '/home': ((context) => Home()),
        '/tasks': ((context) => tasks()),
        '/favourite': ((context) => favourite()),
      },
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(),
      bottomNavigationBar: const BottomBar(currentIndex: 0),
    );
  }
}
