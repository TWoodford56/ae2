import 'package:ae2/models/task.dart';
import 'package:ae2/utils/task_parser.dart.dart';
import 'package:flutter/material.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _taskList =[
];
  List<Task> get taskList => _taskList;
  Future<void> loadTasks(BuildContext context) async {
    try {
      final jsonString = await DefaultAssetBundle.of(context)
          .loadString('assets/tasks-3.json');
      final tasks = TaskParser.parse(jsonString);
      _taskList = tasks;
      notifyListeners();
    } catch (e) {
      print('Error: $e');
    }
  }
}
