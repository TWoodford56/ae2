import 'package:ae2/Pages/add_task.dart';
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
  // titles of the sections that are folded up right now
  final Set<String> _collapsed = {};

  @override
  void initState() {
    // load tasks as soon as the screen opens
    Provider.of<TaskProvider>(context, listen: false).loadTasks(context);
    super.initState();
  }

  Widget _sectionHeader(BuildContext context, String title, int count) {
    final isCollapsed = _collapsed.contains(title);

    return InkWell(
      onTap: () => setState(() {
        // tap toggles folded or not
        isCollapsed ? _collapsed.remove(title) : _collapsed.add(title);
      }),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$title ($count)',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Icon(isCollapsed ? Icons.expand_more : Icons.expand_less),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskData = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Tasks')),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader(context, 'Due', taskData.dueList.length),

          // skip building the cards when the section is collapsed
          if (!_collapsed.contains('Due'))
            for (final task in taskData.dueList)
              TaskCard(task: task, helpers: Helpers()),

          _sectionHeader(context, 'Overdue', taskData.overdueList.length),

          if (!_collapsed.contains('Overdue'))
            for (final task in taskData.overdueList)
              TaskCard(task: task, helpers: Helpers()),

          _sectionHeader(context, 'Submitted', taskData.submittedList.length),

          if (!_collapsed.contains('Submitted'))
            for (final task in taskData.submittedList)
              TaskCard(task: task, helpers: Helpers()),
        ],
      ),

      // this is how you get to the personal task form
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),

      bottomNavigationBar: const BottomBar(currentIndex: 1),
    );
  }
}
