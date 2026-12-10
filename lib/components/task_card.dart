import 'package:ae2/models/task.dart';
import 'package:ae2/Pages/task_details.dart';
import 'package:flutter/material.dart';
import 'package:ae2/helpers/helpers.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.isDetails = false,
    required this.helpers,
  });

  final Task task;
  final bool isDetails;
  final Helpers helpers;

  @override
  Widget build(BuildContext context) {
    // border colour and status text both come from the same due/overdue/submitted check
    final outline = helpers.colourSelect(task);
    final status = helpers.taskSort(task);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: outline, width: 2),
      ),

      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),

        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Due Date: ${task.duedate}'),

            if (task.course.trim().isNotEmpty) Text('Course: ${task.course}'),

            Text(task.isPersonal ? 'Personal task · $status' : status),

            // personal tasks don't get graded so no grade line for them
            if (!task.isPersonal)
              Text(
                task.marked == 'True'
                    ? 'Grade: ${task.marksacheived}/${task.marksavailable}'
                    : 'Not graded',
              ),
          ],
        ),

        leading: CircleAvatar(
          backgroundColor: outline,
          child: Icon(
            task.isPersonal ? Icons.edit_note : Icons.assignment,
            color: Colors.black87,
          ),
        ),

        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: DefaultTextStyle.of(context).style,
                    children: [
                      TextSpan(
                        text: 'Description: ',
                        style: Theme.of(context).textTheme.labelLarge!
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: task.description),
                    ],
                  ),
                ),

                // already on the details page so no point linking to itself
                if (!isDetails)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetails(task: task),
                        ),
                      );
                    },
                    child: const Text('Read More'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
