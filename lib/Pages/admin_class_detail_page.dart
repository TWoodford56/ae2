import 'package:flutter/material.dart';

import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/grade_dialog.dart';
import 'package:ae2/components/grading_table.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

// Grading grid for one class.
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

  // keeps track of switch changes locally so the toggle moves straight away
  // instead of waiting for the database to answer
  final Map<String, bool> _visible = {};

  Future<void> _toggleVisible(Assignment a, bool value) async {
    final previous = _visible[a.id] ?? a.visible;
    setState(() => _visible[a.id] = value);
    try {
      await AdminApi.setVisible(a.id, value);
    } on Exception catch (e) {
      if (!mounted) return;
      // save failed so put the switch back how it was
      setState(() => _visible[a.id] = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not change visibility: $e')),
      );
    }
  }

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
    if (saved && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Grade saved')));
      _reload();
    }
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
          // whole page scrolls now, before the table kept getting squashed
          // when there were lots of assignments
          return ListView(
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
              for (final a in gradebook.assignments)
                SwitchListTile(
                  dense: true,
                  title: Text(a.title),
                  subtitle: Text(
                    (_visible[a.id] ?? a.visible)
                        ? 'Visible to students'
                        : 'Hidden from students',
                  ),
                  value: _visible[a.id] ?? a.visible,
                  onChanged: (v) => _toggleVisible(a, v),
                ),
              const Divider(),
              GradingTable(
                students: students,
                gradebook: gradebook,
                onGrade: _grade,
              ),
            ],
          );
        },
      ),
    );
  }
}
