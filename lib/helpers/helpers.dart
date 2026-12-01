import 'package:ae2/models/task.dart';

class Helpers {
  void dateSort(List<Task> tasks) {
    final parsed = {for (final t in tasks) t: DateTime.parse(t.duedate)};
    tasks.sort((a, b) => parsed[a]!.compareTo(parsed[b]!));
  }
}
