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

  Future<void> _toggleVisible(Assignment a, bool value) async {
    try {
      await AdminApi.setVisible(a.id, value);
    } on AdminApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
    if (mounted) _reload();
  }

  Future<void> _create() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _NewAssignmentDialog(schoolClass: widget.schoolClass),
    );
    if (created == true && mounted) _reload();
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('New task'),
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
              for (final a in gradebook.assignments)
                SwitchListTile(
                  dense: true,
                  title: Text(a.title),
                  subtitle: Text(
                    a.visible ? 'Visible to students' : 'Hidden from students',
                  ),
                  value: a.visible,
                  onChanged: (v) => _toggleVisible(a, v),
                ),
              const Divider(),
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

class _NewAssignmentDialog extends StatefulWidget {
  const _NewAssignmentDialog({required this.schoolClass});

  final SchoolClass schoolClass;

  @override
  State<_NewAssignmentDialog> createState() => _NewAssignmentDialogState();
}

class _NewAssignmentDialogState extends State<_NewAssignmentDialog> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _marks = TextEditingController(text: '$defaultMarksAvailable');
  DateTime? _due;
  bool _visible = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _marks.dispose();
    super.dispose();
  }

  String _format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _due = picked);
  }

  Future<void> _save() async {
    final marks = int.tryParse(_marks.text.trim());
    if (_title.text.trim().isEmpty || _due == null || marks == null) {
      setState(() => _error = 'Enter a title, due date and marks.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AdminApi.createAssignment(
        schoolClass: widget.schoolClass,
        title: _title.text.trim(),
        description: _description.text.trim(),
        dueDate: _format(_due!),
        marksAvailable: marks,
        visible: _visible,
      );
      if (mounted) Navigator.pop(context, true);
    } on AdminApiException catch (e) {
      setState(() {
        _saving = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: _marks,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Marks available'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(_due == null ? 'Pick due date' : _format(_due!)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Visible to students'),
              value: _visible,
              onChanged: (v) => setState(() => _visible = v),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Create'),
        ),
      ],
    );
  }
}
