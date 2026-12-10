import 'package:ae2/models/task.dart';
import 'package:ae2/Pages/task_details.dart';
import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/material.dart';
import 'package:ae2/helpers/helpers.dart';

class TaskCard extends StatelessWidget {
  //constructor
  const TaskCard({
    super.key,
    required this.task,
    this.isDetails = false,
    required this.helpers,
  });

  //key variables
  final Task task;
  final bool isDetails;
  final Helpers helpers;

  @override
  Widget build(BuildContext context) {
    final outline = helpers.colourSelect(task);
    return Card(
      color: AppColours.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: outline, width: 4),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(task.title),
            Text("${task.marksacheived.toString()}/${task.marksavailable}"),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Due Date: ${task.duedate}"),
            Text("Course: ${task.course}"),
          ],
        ),
        leading: CircleAvatar(
          child: const Icon(Icons.assignment),
          backgroundColor: outline,
        ),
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
