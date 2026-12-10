import 'package:flutter/material.dart';

class AppColours {
  AppColours._();

  // Brand
  static const Color seed = Color(0xFF39478F);
  // seed is what the theme's colour scheme gets built from
  static const Color primary = seed;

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
  static const Color navSelected = primary;
  static const Color navUnselected = Color(0xFF616575);

  // Surfaces
  static const Color background = Color(0xFFE9EAF6);
  static const Color surface = Colors.white;
  static const Color transparent = Colors.transparent;
}
