import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';
import 'package:flutter/material.dart';
import 'package:ae2/Pages/pdf_screen.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:provider/provider.dart';

class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key, required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            tooltip: 'Toggle done',
            icon: const Icon(Icons.check_circle_outline),
            // marks it done or not done then goes back
            onPressed: () {
              context.read<TaskProvider>().toggleSubmitted(task);
              Navigator.pop(context);
            },
          ),
          // only personal tasks can be deleted, the admin ones belong to the teacher
          if (task.isPersonal)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                context.read<TaskProvider>().deletePersonalTask(task);
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: Column(
        children: [
          TaskCard(task: task, isDetails: true, helpers: Helpers()),
          Text(
            'Task Documents',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          // show a message if there's nothing attached
          if (task.materials.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No documents attached'),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: task.materials.length,
              itemBuilder: (context, index) {
                final path = task.materials[index];
                return ListTile(
                  leading: const Icon(Icons.picture_as_pdf),
                  // just the file name, not the whole asset path
                  title: Text(path.split('/').last),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfScreen(assetPath: path),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
