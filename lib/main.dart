import 'package:ae2/Pages/favourite.dart';
import 'package:ae2/Pages/saved.dart';
import 'package:ae2/components/task_card.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
        '/saved': ((context) => saved()),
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
  int _currentIndex = 0;

  @override
  void initState() {
    Provider.of<TaskProvider>(context, listen: false).loadTasks(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final taskData = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Tasks')),
      body: Center(
        child: ListView.builder(
          itemCount: taskData.taskList.length,
          itemBuilder: (context, index) {
            final task = taskData.taskList[index];
            return TaskCard(task: task);
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.save), label: 'Saved'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_sharp),
            label: 'Favourites',
          ),
        ],
        onTap: (value) {
          setState(() {
            _currentIndex = value;
          });
          if (_currentIndex == 0) {
            Navigator.pushNamed(context, '/home');
          } else if (_currentIndex == 1) {
            Navigator.pushNamed(context, '/saved');
          } else {
            Navigator.pushNamed(context, '/favourite');
          }
        },
      ),
    );
  }
}
