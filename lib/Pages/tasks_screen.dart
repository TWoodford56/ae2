import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:provider/provider.dart';

class tasks extends StatefulWidget {
  const new({super.key});

  @override
  State<tasks> createState() => _tasksState();
}

class _tasksState extends State<tasks> {
  @override
  void initState() {
    Provider.of<TaskProvider>(context, listen: false).loadTasks(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final taskData = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Tasks')),
      body: Center(
        child: ListView.builder(
          itemCount: taskData.taskList.length,
          itemBuilder: (context, index) {
            final task = taskData.taskList[index];
            return TaskCard(task: task, helpers: Helpers());
          },
        ),
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 1),
    );
  }
}
