/// Typed models for the admin (teacher) side of the app.
///
/// These replace raw `Map`s so the UI never has to know the database's
/// field names or do unchecked casts.
library;

/// Marks used when an assignment does not specify `marksavailable`.
const int defaultMarksAvailable = 100;

/// Where a student's work for one assignment currently stands.
enum SubmissionStatus {
  notSubmitted('Not submitted'),
  toMark('To mark'),
  marked('Marked');

  const SubmissionStatus(this.label);
  final String label;
}

/// A class owned by the logged-in admin.
class SchoolClass {
  const SchoolClass({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.students,
  });

  final String id;
  final String name;
  final String? ownerUid;

  /// Student uid -> email (falls back to the uid when no email is stored).
  final Map<String, String> students;

  factory SchoolClass.fromJson(String id, Map<dynamic, dynamic> json) {
    final rawStudents = json['students'];
    return SchoolClass(
      id: id,
      name: json['name'] as String? ?? id,
      ownerUid: json['ownerUid'] as String?,
      students: {
        if (rawStudents is Map)
          for (final entry in rawStudents.entries)
            '${entry.key}': _emailOf(entry.value) ?? '${entry.key}',
      },
    );
  }

  static String? _emailOf(Object? student) =>
      student is Map ? student['email'] as String? : null;
}

/// An assignment set for a class.
class Assignment {
  const Assignment({
    required this.id,
    required this.classId,
    required this.title,
    required this.marksAvailable,
    this.dueDate,
    this.visible = true,
  });

  final String id;
  final String? classId;
  final String title;
  final int marksAvailable;

  /// Null when the stored due date is missing or malformed.
  final DateTime? dueDate;

  /// Students only see the assignment when this is true. Admins always do.
  final bool visible;

  factory Assignment.fromJson(String id, Map<dynamic, dynamic> json) {
    return Assignment(
      id: id,
      classId: json['classId'] as String?,
      title: json['title'] as String? ?? id,
      marksAvailable:
          (json['marksavailable'] as num?)?.toInt() ?? defaultMarksAvailable,
      dueDate: _parseDueDate(json['duedate']),
      // Older records have no flag; treat them as visible.
      visible: json['visible'] != false && json['visible'] != 'False',
    );
  }

  /// Parses the database's `d/m/yy` or `d/m/yyyy` format.
  static DateTime? _parseDueDate(Object? raw) {
    if (raw is! String) return null;
    final parts = raw.split('/').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    final year = parts[2]! < 100 ? parts[2]! + 2000 : parts[2]!;
    return DateTime(year, parts[1]!, parts[0]!);
  }
}

/// One student's submission (and grade, once marked) for one assignment.
class Submission {
  const Submission({
    required this.submitted,
    required this.marked,
    this.marksAchieved,
    this.marksAvailable,
    this.feedback = '',
    this.comments = '',
  });

  final bool submitted;
  final bool marked;
  final int? marksAchieved;

  /// Per-submission override; null means use the assignment's total.
  final int? marksAvailable;
  final String feedback;
  final String comments;

  factory Submission.fromJson(Map<dynamic, dynamic> json) {
    return Submission(
      submitted: json['submitted'] == true,
      marked: json['marked'] == true,
      marksAchieved: (json['marksAchieved'] as num?)?.toInt(),
      marksAvailable: (json['marksAvailable'] as num?)?.toInt(),
      feedback: json['feedback'] as String? ?? '',
      comments: json['comments'] as String? ?? '',
    );
  }

  SubmissionStatus get status {
    if (!submitted) return SubmissionStatus.notSubmitted;
    if (!marked) return SubmissionStatus.toMark;
    return SubmissionStatus.marked;
  }
}

/// Everything needed to render a class's grading table.
class ClassGradebook {
  const ClassGradebook({required this.assignments, required this.submissions});

  final List<Assignment> assignments;

  /// Student uid -> assignment id -> submission.
  final Map<String, Map<String, Submission>> submissions;

  Submission? submissionFor(String studentUid, String assignmentId) =>
      submissions[studentUid]?[assignmentId];

  /// Number of submitted pieces of work still waiting for a grade.
  int get toMarkCount => submissions.values
      .expand((byAssignment) => byAssignment.values)
      .where((s) => s.status == SubmissionStatus.toMark)
      .length;
}

/// Everything the admin home and calendar screens need across all classes.
class AdminOverview {
  const AdminOverview({required this.classes, required this.gradebooks});

  final List<SchoolClass> classes;

  /// Class id -> that class's assignments and submissions.
  final Map<String, ClassGradebook> gradebooks;

  int get studentCount =>
      classes.fold(0, (total, c) => total + c.students.length);

  int get assignmentCount =>
      gradebooks.values.fold(0, (total, g) => total + g.assignments.length);

  int get toMarkCount =>
      gradebooks.values.fold(0, (total, g) => total + g.toMarkCount);

  int toMarkFor(SchoolClass schoolClass) =>
      gradebooks[schoolClass.id]?.toMarkCount ?? 0;

  /// Every assignment that has a valid due date, paired with its class.
  List<({SchoolClass schoolClass, Assignment assignment})> get deadlines => [
    for (final c in classes)
      for (final a in gradebooks[c.id]?.assignments ?? const <Assignment>[])
        if (a.dueDate != null) (schoolClass: c, assignment: a),
  ];
}
