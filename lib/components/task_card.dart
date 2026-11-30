import 'package:ae2/models/task.dart';
import 'package:ae2/Pages/task_details.dart';
import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, this.isDetails = false});
  final Task task;
  final bool isDetails;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text(task.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Due Date: ${task.duedate}"),
            Text("Course: ${task.course}"),
          ],
        ),
        leading: const CircleAvatar(child: Icon(Icons.assignment)),
        children: [
          Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(left: 75),
            child: Column(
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
                      TextSpan(text: '${task.description}:'),
                    ],
                  ),
                ),
                isDetails
                    ? Text("")
                    : TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TaskDetails(task: task),
                            ),
                          );
                        },
                        child: Text('Read More'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
