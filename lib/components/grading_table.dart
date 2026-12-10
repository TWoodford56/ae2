import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/material.dart';
import 'package:ae2/models/admin_models.dart';

// Called when the admin taps a submitted cell to grade it.
typedef GradeCallback = void Function(
  String studentUid,
  String studentEmail,
  Assignment assignment,
  Submission submission,
);

// Students (rows) x assignments (columns), each cell showing grading status.
class GradingTable extends StatelessWidget {
  const GradingTable({
    super.key,
    required this.students,
    required this.gradebook,
    required this.onGrade,
  });

  // Student uid -> email.
  final Map<String, String> students;
  final ClassGradebook gradebook;
  final GradeCallback onGrade;

  static const _statusColors = {
    SubmissionStatus.notSubmitted: AppColours.gradeNotSubmitted,
    SubmissionStatus.toMark: AppColours.gradeToMark,
    SubmissionStatus.marked: AppColours.gradeMarked,
  };

  static String _cellText(Submission? submission, Assignment assignment) {
    final status = submission?.status ?? SubmissionStatus.notSubmitted;
    if (status != SubmissionStatus.marked) return status.label;
    // marked means submission isn't null, so the ! is safe here
    final total = submission!.marksAvailable ?? assignment.marksAvailable;
    return '${submission.marksAchieved}/$total';
  }

  DataCell _buildCell(String uid, String email, Assignment assignment) {
    final submission = gradebook.submissionFor(uid, assignment.id);
    final status = submission?.status ?? SubmissionStatus.notSubmitted;
    return DataCell(
      Text(
        _cellText(submission, assignment),
        style: TextStyle(
          color: _statusColors[status],
          fontWeight: FontWeight.w600,
        ),
      ),
      // Only submitted work can be graded.
      onTap: status == SubmissionStatus.notSubmitted
          ? null
          : () => onGrade(uid, email, assignment, submission!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignments = gradebook.assignments;
    // Vertical scroll for many students, horizontal for many assignments.
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            const DataColumn(label: Text('Student')),
            for (final a in assignments) DataColumn(label: Text(a.title)),
          ],
          rows: [
            for (final student in students.entries)
              DataRow(
                cells: [
                  DataCell(Text(student.value)),
                  for (final a in assignments)
                    _buildCell(student.key, student.value, a),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
