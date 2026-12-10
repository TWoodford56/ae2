import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:provider/provider.dart';

class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

class _homeState extends State<home> {
  @override
  void initState() {
    Provider.of<TaskProvider>(context, listen: false).loadTasks(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final taskData = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => taskData.loadTasks(context),
          ),
          const LogoutButton(),
        ],
      ),
      body: Center(
        child: ListView.builder(
          itemCount: taskData.taskList.length,
          itemBuilder: (context, index) {
            final task = taskData.taskList[index];
            return TaskCard(task: task, helpers: Helpers());
          },
        ),
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 0),
    );
  }
}
