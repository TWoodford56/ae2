import 'package:flutter/material.dart';

class AppColours {
  AppColours._();

  // Brand
  static const Color seed = Colors.indigo;
  static const Color primary = Color(0xFF7188C4);

  // Task status
  static const Color due = Color(0xFF7188C4);
  static const Color overdue = Color(0xFFD97979);
  static const Color submitted = Color(0xFF68A985);

  // Calendar
  static const Color adminEvent = Color(0xFF7188C4);
  static const Color personalEvent = Color(0xFFA99BC8);

  // Grading status
  static const Color gradeNotSubmitted = Colors.grey;
  static const Color gradeToMark = Colors.orange;
  static const Color gradeMarked = Colors.green;

  // Navigation
  static const Color navSelected = Colors.blueAccent;
  static const Color navUnselected = Colors.grey;

  // Surfaces
  static const Color surface = Color(0xFFFFFFFF);
  static const Color transparent = Colors.transparent;
}
