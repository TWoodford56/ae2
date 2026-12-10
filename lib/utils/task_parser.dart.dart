import 'dart:convert';

import 'package:ae2/models/task.dart';

class TaskParser {
  static List<Task> parse(String jsonString) {
    // expects a json array of task objects
    final List<dynamic> parsedJsonList = json.decode(jsonString);
    return parsedJsonList
        .map((jsonItem) => Task.fromJson(jsonItem as Map<String, dynamic>))
        .toList();
  }
}
