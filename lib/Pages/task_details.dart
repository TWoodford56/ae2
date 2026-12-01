import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';
import 'package:flutter/material.dart';

class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key, required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Task Details')),
      body: Container(
        child: Column(
          children: [
            TaskCard(task: task, isDetails: true, helpers: Helpers()), //change
            Text(
              'Task Documents',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(
              height: 200,
              width: double.infinity,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: task.materials.length,
                itemBuilder: (content, index) {
                  return Card(
                    elevation: 4.0,
                    child: Image.network(task.materials[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
