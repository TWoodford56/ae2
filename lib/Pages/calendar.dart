import 'package:ae2/components/bottom_bar.dart';
import 'package:flutter/material.dart';

class calendar extends StatefulWidget {
  const new({super.key});

  @override
  State<calendar> createState() => _calendarState();
}

class _calendarState extends State<calendar> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Calendar')),
      bottomNavigationBar: const BottomBar(currentIndex: 2),
    );
  }
}
