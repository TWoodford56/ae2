import 'package:flutter/material.dart';

import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/grade_dialog.dart';
import 'package:ae2/components/grading_table.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

/// Grading grid for one class.
class AdminClassDetailPage extends StatefulWidget {
  const AdminClassDetailPage({super.key, required this.schoolClass});

  final SchoolClass schoolClass;

  @override
  State<AdminClassDetailPage> createState() => _AdminClassDetailPageState();
}

class _AdminClassDetailPageState extends State<AdminClassDetailPage> {
  late Future<ClassGradebook> _gradebook = _load();

  Future<ClassGradebook> _load() => AdminApi.gradebook(widget.schoolClass.id);

  void _reload() => setState(() => _gradebook = _load());

  Future<void> _grade(
    String studentUid,
    String studentEmail,
    Assignment assignment,
    Submission submission,
  ) async {
    final saved = await GradeDialog.show(
      context,
      classId: widget.schoolClass.id,
      studentUid: studentUid,
      studentEmail: studentEmail,
      assignment: assignment,
      submission: submission,
    );
    if (saved && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final students = widget.schoolClass.students;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.schoolClass.name),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
        ],
      ),
      body: AsyncBody<ClassGradebook>(
        future: _gradebook,
        builder: (context, gradebook) {
          if (gradebook.assignments.isEmpty) {
            return const Center(
              child: Text('No assignments for this class yet.'),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${students.length} students  |  '
                  '${gradebook.assignments.length} assignments  |  '
                  '${gradebook.toMarkCount} to mark',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: GradingTable(
                  students: students,
                  gradebook: gradebook,
                  onGrade: _grade,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
