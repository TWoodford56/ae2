import 'package:ae2/models/task.dart';

class Helpers {
  /// Parses dates in "dd/MM/yy" (or "dd/MM/yyyy") format.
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

  int colourSelect(Task task) {
    if (task.submitted == "True") {
      return 0xFF16A34A;
    } else if (parseDate(task.duedate).isBefore(DateTime.now())) {
      return 0xFFDC2626;
    } else {
      return 0xFFB0B0B0;
    }
  }
}
