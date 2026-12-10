import 'dart:convert';

import 'package:ae2/models/task.dart';
import 'package:ae2/services/auth_services.dart';
import 'package:flutter/material.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:http/http.dart' as http;

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _taskList = [];
  List<Task> _dueList = [];
  List<Task> _overdueList = [];
  List<Task> _submittedList = [];
  List<Task> get taskList => _taskList;
  List<Task> get dueList => _dueList;
  List<Task> get overdueList => _overdueList;
  List<Task> get submittedList => _submittedList;

  Uri _uri(String path) =>
      Uri.https(dbHost, '$path.json', {'auth': AuthService.idToken});
  String get _userPath => 'users/${AuthService.uid}';

  // Personal tasks live under the user; class assignments use the same
  // `submissions/classId/uid/assignmentId` node the admin grades from.
  String _pathFor(Task task) => task.isPersonal
      ? '$_userPath/personalTasks/${task.id}'
      : 'submissions/${task.classId}/${AuthService.uid}/${task.id}';

  Future<Map<String, dynamic>> _getMap(String path) async {
    final response = await http.get(_uri(path));
    if (response.statusCode != 200) {
      throw Exception('GET $path failed: ${response.statusCode}');
    }
    final body = json.decode(response.body);
    return body is Map ? Map<String, dynamic>.from(body) : {};
  }

  // recalculates the due/overdue/submitted lists whenever _tasks changes
  void _rebuild() {
    final helpers = Helpers();
    final tasks = _tasks;
    _taskList = tasks;
    _dueList = tasks.where((t) => helpers.taskSort(t) == "Due").toList();
    _overdueList = tasks
        .where((t) => helpers.taskSort(t) == "Overdue")
        .toList();
    _submittedList = tasks
        .where((t) => helpers.taskSort(t) == "Submitted")
        .toList();
    notifyListeners();
  }

  // Drops all cached tasks so one user's data never shows for the next.
  void clear() {
    _tasks = [];
    _rebuild();
  }

  Future<void> loadTasks(BuildContext context) async {
    try {
      final shared = await _getMap('assignments');
      final progress = await _getMap('$_userPath/assignmentProgress');
      final personal = await _getMap('$_userPath/personalTasks');
      final myClasses = (await _getMap('$_userPath/classes')).keys.toSet();
      // Marks, feedback and submitted flags saved by the admin, per class.
      final submissions = <String, Map<String, dynamic>>{};
      for (final classId in myClasses) {
        try {
          submissions[classId] = await _getMap(
            'submissions/$classId/${AuthService.uid}',
          );
        } catch (e) {
          // No access to this class's submissions yet; show the task unmarked.
        }
      }

      // merge order matters: assignment first, then progress, then admin's
      // submission data on top so the grade/feedback wins
      _tasks = [
        for (final e in shared.entries)
          // Students only see visible assignments for classes they are in.
          if (e.value is Map &&
              (e.value as Map)['visible'] != false &&
              (e.value as Map)['visible'] != 'False' &&
              myClasses.contains((e.value as Map)['classId']))
            Task.fromJson({
              ...Map<String, dynamic>.from(e.value as Map),
              if (progress[e.key] is Map)
                ...Map<String, dynamic>.from(progress[e.key] as Map),
              if (submissions[(e.value as Map)['classId']]?[e.key] is Map)
                ...Map<String, dynamic>.from(
                  submissions[(e.value as Map)['classId']]![e.key] as Map,
                ),
            }, id: e.key),
        for (final e in personal.entries)
          if (e.value is Map)
            Task.fromJson({
              ...Map<String, dynamic>.from(e.value as Map),
              'isPersonal': true,
            }, id: e.key),
      ];
      _rebuild();
    } catch (e) {
      debugPrint('Error: $e');
      _tasks = [];
      _rebuild();
    }
  }

  Future<void> addTask(Task task) async {
    try {
      final response = await http.post(
        _uri('$_userPath/personalTasks'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({...task.toJson(), 'isPersonal': true}),
      );
      if (response.statusCode != 200) {
        throw Exception('POST failed: ${response.statusCode}');
      }
      // firebase sends back the generated key as 'name'
      final key = json.decode(response.body)['name'] as String;
      _tasks = [..._tasks, task.copyWith(id: key)];
      _rebuild();
    } catch (e) {
      debugPrint('Error adding task: $e');
    }
  }

  Future<void> deletePersonalTask(Task task) async {
    if (task.id == null) return;
    try {
      final response = await http.delete(_uri(_pathFor(task)));
      if (response.statusCode != 200) {
        throw Exception('DELETE failed: ${response.statusCode}');
      }
      _tasks = _tasks.where((t) => t != task).toList();
      _rebuild();
    } catch (e) {
      debugPrint('Error deleting task: $e');
    }
  }

  Future<void> toggleSubmitted(Task task) async {
    final i = _tasks.indexOf(task);
    if (i < 0 || task.id == null) return;
    // flip whatever it is now, local list only updates once the db says ok
    final isSubmitted = task.submitted != 'True';
    final updated = task.copyWith(submitted: isSubmitted ? 'True' : 'False');
    try {
      final response = await http.patch(
        _uri(_pathFor(task)),
        body: json.encode({'submitted': isSubmitted}),
      );
      if (response.statusCode != 200) {
        throw Exception('Update failed: ${response.statusCode}');
      }
      _tasks = [..._tasks]..[i] = updated;
      _rebuild();
    } catch (e) {
      debugPrint('Error updating task: $e');
    }
  }
}
