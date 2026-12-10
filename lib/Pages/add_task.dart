import 'package:ae2/models/task.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _course = TextEditingController();
  final _description = TextEditingController();
  DateTime? _dueDate;
  bool _submitAttempted = false;

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _description.dispose();
    super.dispose();
  }

  // dd/mm/yy, same format the other tasks use for dates
  String _format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    // flag so the date error only shows once they've tried to save
    setState(() => _submitAttempted = true);
    if (!_formKey.currentState!.validate() || _dueDate == null) return;
    final task = Task(
      // personal tasks never come from the server so most fields are just blank defaults
      title: _title.text.trim(),
      lecturer: '',
      // no course typed means it just goes under Personal
      course: _course.text.trim().isEmpty ? 'Personal' : _course.text.trim(),
      duedate: _format(_dueDate!),
      setdate: _format(DateTime.now()),
      submitted: 'False',
      marked: 'False',
      marksavailable: 0,
      marksacheived: 0,
      visible: 'True',
      description: _description.text.trim(),
      feedback: '',
      materials: const [],
      isPersonal: true,
    );
    await context.read<TaskProvider>().addTask(task);
    // widget might be gone after the await so check mounted
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Personal Task')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _course,
              decoration: const InputDecoration(
                labelText: 'Course / category (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _dueDate == null
                    ? 'Pick due date'
                    : 'Due: ${_format(_dueDate!)}',
              ),
            ),
            // date isn't a form field so the validator can't catch it, show the error by hand
            if (_submitAttempted && _dueDate == null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  'Choose a due date',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Add Task')),
          ],
        ),
      ),
    );
  }
}
