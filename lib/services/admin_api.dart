import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:ae2/models/admin_models.dart';

import 'auth_services.dart';

// Thrown when a database request returns an unexpected status code.
class AdminApiException implements Exception {
  const AdminApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

// Database access for the admin (teacher) screens.
class AdminApi {
  AdminApi._();

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  // Builds an authenticated Realtime Database URL for [path].
  static Uri _uri(String path) => Uri.https(dbHost, '$path.json', {
    // The token lets the database rules identify the user.
    'auth': AuthService.idToken!,
  });

  // GET [path] and return the node as a map ({} when it is empty).
  static Future<Map<String, dynamic>> _getMap(String path) async {
    final response = await http.get(_uri(path));
    if (response.statusCode != 200) {
      throw AdminApiException(
        'GET $path failed: ${response.statusCode} ${response.body}',
      );
    }
    final data = json.decode(response.body);
    return data is Map ? Map<String, dynamic>.from(data) : {};
  }

  // Classes owned by the logged-in admin (filtered in the app).
  static Future<List<SchoolClass>> myClasses() async {
    final all = await _getMap('classes');
    return [
      for (final entry in all.entries)
        if (entry.value is Map && entry.value['ownerUid'] == AuthService.uid)
          SchoolClass.fromJson(entry.key, entry.value),
    ];
  }

  // Every assignment in the database.
  static Future<List<Assignment>> _allAssignments() async {
    final all = await _getMap('assignments');
    return [
      for (final entry in all.entries)
        if (entry.value is Map) Assignment.fromJson(entry.key, entry.value),
    ];
  }

  // Assignments belonging to [classId] (filtered in the app).
  static Future<List<Assignment>> _assignmentsFor(String classId) async {
    final all = await _allAssignments();
    return all.where((a) => a.classId == classId).toList();
  }

  // Student uid -> assignment id -> submission, for one class.
  static Future<Map<String, Map<String, Submission>>> _submissionsFor(
    String classId,
  ) async {
    final all = await _getMap('submissions/$classId');
    return {
      for (final student in all.entries)
        if (student.value is Map)
          student.key: {
            for (final entry in (student.value as Map).entries)
              if (entry.value is Map)
                '${entry.key}': Submission.fromJson(entry.value),
          },
    };
  }

  // Loads a class's assignments and submissions together.
  static Future<ClassGradebook> gradebook(String classId) async {
    // Start both requests before awaiting so they run in parallel.
    final assignments = _assignmentsFor(classId);
    final submissions = _submissionsFor(classId);
    return ClassGradebook(
      assignments: await assignments,
      submissions: await submissions,
    );
  }

  // Loads every class the admin owns with its assignments and submissions.
  static Future<AdminOverview> overview() async {
    final classes = await myClasses();
    final assignments = await _allAssignments();
    // One submissions request per class, all in parallel.
    final submissions = await Future.wait(
      classes.map((c) => _submissionsFor(c.id)),
    );
    return AdminOverview(
      classes: classes,
      gradebooks: {
        for (var i = 0; i < classes.length; i++)
          classes[i].id: ClassGradebook(
            assignments: assignments
                .where((a) => a.classId == classes[i].id)
                .toList(),
            submissions: submissions[i],
          ),
      },
    );
  }

  // Saves a grade. PATCH only changes the listed fields.
  // 
  // Throws [AdminApiException] if the database rejects the write.
  static Future<void> saveGrade({
    required String classId,
    required String studentUid,
    required String assignmentId,
    required int marks,
    required String feedback,
    required String comments,
  }) async {
    final path = 'submissions/$classId/$studentUid/$assignmentId';
    final response = await http.patch(
      _uri(path),
      headers: _jsonHeaders,
      body: json.encode({
        'marked': true,
        'marksAchieved': marks,
        'feedback': feedback,
        'comments': comments,
      }),
    );
    if (response.statusCode != 200) {
      throw AdminApiException(
        'PATCH $path failed: ${response.statusCode} ${response.body}',
      );
    }
  }

  // Creates an assignment for [schoolClass]. Admins set [visible] up front.
  static Future<void> createAssignment({
    required SchoolClass schoolClass,
    required String title,
    required String description,
    required String dueDate,
    required int marksAvailable,
    required bool visible,
  }) async {
    // set date is stored as dd/mm/yy to match how due dates look
    final d = DateTime.now();
    final setDate =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';
    final response = await http.post(
      _uri('assignments'),
      headers: _jsonHeaders,
      body: json.encode({
        'classId': schoolClass.id,
        'title': title,
        'course': schoolClass.name,
        'description': description,
        'duedate': dueDate,
        'setdate': setDate,
        'marksavailable': marksAvailable,
        'visible': visible,
      }),
    );
    if (response.statusCode != 200) {
      throw AdminApiException(
        'POST assignments failed: ${response.statusCode} ${response.body}',
      );
    }
  }

  // Shows or hides an assignment from students.
  static Future<void> setVisible(String assignmentId, bool visible) async {
    final path = 'assignments/$assignmentId';
    final response = await http.patch(
      _uri(path),
      headers: _jsonHeaders,
      body: json.encode({'visible': visible}),
    );
    if (response.statusCode != 200) {
      throw AdminApiException(
        'PATCH $path failed: ${response.statusCode} ${response.body}',
      );
    }
  }
}
