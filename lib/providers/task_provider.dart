import 'package:ae2/models/task.dart';
import 'package:ae2/utils/task_parser.dart.dart';
import 'package:flutter/material.dart';
import 'package:ae2/helpers/helpers.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _taskList =[
];
  List<Task> _dueList =[
];
  List<Task> _overdueList =[
];
  List<Task> _submittedList =[
];
  List<Task> get taskList => _taskList;
  List<Task> get dueList => _dueList;
  List<Task> get overdueList => _overdueList;
  List<Task> get submittedList => _submittedList;
  Future<void> loadTasks(BuildContext context) async {
    try {
      final jsonString = await DefaultAssetBundle.of(context)
          .loadString('assets/tasks-3.json');
      final tasks = TaskParser.parse(jsonString);
      final helpers = Helpers();
      _taskList = tasks;
      _dueList = tasks.where((t) => helpers.taskSort(t) == "Due").toList();
      _overdueList =
          tasks.where((t) => helpers.taskSort(t) == "Overdue").toList();
      _submittedList =
          tasks.where((t) => helpers.taskSort(t) == "Submitted").toList();
      notifyListeners();
    } catch (e) {
      print('Error: $e');
    }
  }
}
