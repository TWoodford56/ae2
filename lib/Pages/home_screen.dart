import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/components/task_card.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/theme/app_colours.dart';
import 'package:ae2/models/task.dart';
import 'package:flutter/material.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:provider/provider.dart';

class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

class _homeState extends State<home> {
  //how many of the most pressing tasks to show in each section
  static const int _sectionLimit = 2;

  //same colours the task cards use for each status
  static const Color _dueColour = AppColours.due;
  static const Color _overdueColour = AppColours.overdue;
  static const Color _submittedColour = AppColours.submitted;

  @override
  void initState() {
    // get fresh tasks whenever the page opens
    Provider.of<TaskProvider>(context, listen: false).loadTasks(context);
    super.initState();
  }

  //returns a copy of the tasks sorted by due date, soonest first
  List<Task> _sorted(List<Task> tasks) {
    // copy first so sorting doesn't mess with the provider's own list
    final copy = [...tasks];
    Helpers().dateSort(copy);
    return copy;
  }

  Widget _sectionTitle(String title, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (trailing != null)
            Text(trailing, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskData = Provider.of<TaskProvider>(context);
    final overdue = _sorted(taskData.overdueList);
    final upcoming = _sorted(taskData.dueList);

    //both lists are sorted by date, so the first items are the most pressing:
    //the longest overdue and the soonest due
    final shownOverdue = overdue.take(_sectionLimit).toList();
    final shownUpcoming = upcoming.take(_sectionLimit).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => taskData.loadTasks(context),
          ),
          const LogoutButton(),
        ],
      ),

      //pull down to refresh as well as the button
      body: RefreshIndicator(
        onRefresh: () => taskData.loadTasks(context),
        child: ListView(
          //keeps pull-to-refresh working when the list is short
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _StatTile(
                  label: 'Due',
                  value: taskData.dueList.length,
                  colour: _dueColour,
                  icon: Icons.schedule,
                ),
                _StatTile(
                  label: 'Overdue',
                  value: taskData.overdueList.length,
                  colour: _overdueColour,
                  icon: Icons.warning_amber_rounded,
                ),
                _StatTile(
                  label: 'Submitted',
                  value: taskData.submittedList.length,
                  colour: _submittedColour,
                  icon: Icons.check_circle_outline,
                ),
              ],
            ),

            //only shown when something needs urgent attention
            if (overdue.isNotEmpty) ...[
              _sectionTitle(
                'Overdue',
                trailing: overdue.length > _sectionLimit
                    ? 'Showing $_sectionLimit of ${overdue.length}'
                    : null,
              ),
              for (final task in shownOverdue)
                TaskCard(task: task, helpers: Helpers()),
            ],

            _sectionTitle(
              'Coming up',
              trailing: upcoming.length > _sectionLimit
                  ? 'Showing $_sectionLimit of ${upcoming.length}'
                  : null,
            ),

            // nothing due so show a friendly message instead of blank space
            if (shownUpcoming.isEmpty)
              const _EmptyState(message: 'Nothing due. You are all caught up!'),

            for (final task in shownUpcoming)
              TaskCard(task: task, helpers: Helpers()),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 0),
    );
  }
}

//a summary box showing a count for one task status
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.colour,
    required this.icon,
  });

  final String label;
  final int value;
  final Color colour;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colour, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: colour, size: 24),

              const SizedBox(height: 4),

              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

//friendly message for when a section has nothing in it
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.celebration_outlined,
            size: 40,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
