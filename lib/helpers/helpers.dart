import 'package:ae2/models/task.dart';
import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/painting.dart';

class Helpers {
  DateTime parseDate(String date) {
    final parts = date.split('/');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    var year = int.parse(parts[2]);
    if (year < 100) year += 2000;
    return DateTime(year, month, day);
  }

  void dateSort(List<Task> tasks) {
    final parsed = {for (final t in tasks) t: parseDate(t.duedate)};
    tasks.sort((a, b) => parsed[a]!.compareTo(parsed[b]!));
  }

  Color colourSelect(Task task) {
    switch (taskSort(task)) {
      case "Submitted":
        return AppColours.submitted;
      case "Overdue":
        return AppColours.overdue;
      default:
        return AppColours.due;
    }
  }

  String taskSort(Task task) {
    if (task.submitted == "True") {
      return "Submitted";
    } else if (parseDate(task.duedate).isBefore(DateTime.now())) {
      return "Overdue";
    } else {
      return "Due";
    }
  }
}
