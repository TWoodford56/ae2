import 'package:flutter/material.dart';

import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

// Dialog for entering marks and feedback for one student's submission.
class GradeDialog extends StatefulWidget {
  const GradeDialog({
    super.key,
    required this.classId,
    required this.studentUid,
    required this.studentEmail,
    required this.assignment,
    required this.submission,
  });

  final String classId;
  final String studentUid;
  final String studentEmail;
  final Assignment assignment;
  final Submission submission;

  // Shows the dialog; resolves to true if a grade was saved.
  static Future<bool> show(
    BuildContext context, {
    required String classId,
    required String studentUid,
    required String studentEmail,
    required Assignment assignment,
    required Submission submission,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => GradeDialog(
        classId: classId,
        studentUid: studentUid,
        studentEmail: studentEmail,
        assignment: assignment,
        submission: submission,
      ),
    );
    return saved ?? false;
  }

  @override
  State<GradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends State<GradeDialog> {
  late final TextEditingController _marks;
  late final TextEditingController _feedback;
  late final TextEditingController _comments;
  String? _error;
  bool _saving = false;

  int get _maxMarks => widget.assignment.marksAvailable;

  @override
  void initState() {
    super.initState();
    final s = widget.submission;

    // Pre-fill with the existing grade so re-marking is an edit.
    _marks = TextEditingController(text: s.marked ? '${s.marksAchieved}' : '');
    _feedback = TextEditingController(text: s.feedback);
    _comments = TextEditingController(text: s.comments);
  }

  @override
  void dispose() {
    _marks.dispose();
    _feedback.dispose();
    _comments.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // validate before hitting the db, tryParse gives null if it's not a number
    final marks = int.tryParse(_marks.text.trim());
    if (marks == null || marks < 0 || marks > _maxMarks) {
      setState(() => _error = 'Enter a mark between 0 and $_maxMarks');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });

    try {
      await AdminApi.saveGrade(
        classId: widget.classId,
        studentUid: widget.studentUid,
        assignmentId: widget.assignment.id,
        marks: marks,
        feedback: _feedback.text.trim(),
        comments: _comments.text.trim(),
      );

      // dialog could've been closed while we were waiting on the request
      if (mounted) Navigator.pop(context, true);
    } on Exception {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = 'Save failed (check your permissions)';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.assignment.title} - ${widget.studentEmail}'),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _marks,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Marks (out of $_maxMarks)',
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _feedback,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Feedback'),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _comments,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Additional comments',
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          // disabled while saving so you can't double submit
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
