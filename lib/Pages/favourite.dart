import 'package:ae2/components/bottom_bar.dart';
import 'package:flutter/material.dart';

class favourite extends StatefulWidget {
  const new({super.key});

  @override
  State<favourite> createState() => _favouriteState();
}

class _favouriteState extends State<favourite> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Favourites')),
      bottomNavigationBar: const BottomBar(currentIndex: 2),
    );
  }
}
