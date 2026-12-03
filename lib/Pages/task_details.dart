import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';
import 'package:flutter/material.dart';
import 'package:ae2/Pages/pdf_screen.dart';

class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key, required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Column(
        children: [
          TaskCard(task: task, isDetails: true, helpers: Helpers()), //change
          Text(
            'Task Documents',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Expanded(
            child: ListView.builder(
              itemCount: task.materials.length,
              itemBuilder: (context, index) {
                final path = task.materials[index];
                return ListTile(
                  leading: const Icon(Icons.picture_as_pdf),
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
