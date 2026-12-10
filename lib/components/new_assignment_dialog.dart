import 'package:flutter/material.dart';

import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

// Dialog for creating an assignment. The admin picks which class it is for.
class NewAssignmentDialog extends StatefulWidget {
  const NewAssignmentDialog({super.key, required this.classes});

  final List<SchoolClass> classes;

  // Shows the dialog; resolves to true if an assignment was created.
  static Future<bool> show(
    BuildContext context,
    List<SchoolClass> classes,
  ) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => NewAssignmentDialog(classes: classes),
    );
    return created ?? false;
  }

  @override
  State<NewAssignmentDialog> createState() => _NewAssignmentDialogState();
}

class _NewAssignmentDialogState extends State<NewAssignmentDialog> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _marks = TextEditingController(text: '$defaultMarksAvailable');
  // just default to the first class, admin can change it in the dropdown
  late SchoolClass _class = widget.classes.first;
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
    // don't bother hitting the database if something's missing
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
        schoolClass: _class,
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
            DropdownButtonFormField<SchoolClass>(
              initialValue: _class,
              decoration: const InputDecoration(labelText: 'Class'),
              items: [
                for (final c in widget.classes)
                  DropdownMenuItem(value: c, child: Text(c.name)),
              ],
              onChanged: _saving ? null : (c) => setState(() => _class = c!),
            ),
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
