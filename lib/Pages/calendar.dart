import 'dart:math';

import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/Pages/task_details.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:ae2/theme/app_colours.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class calendar extends StatefulWidget {
  const calendar({super.key});

  @override
  State<calendar> createState() => _calendarState();
}

class _calendarState extends State<calendar> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  static const Color _adminColour = AppColours.adminEvent;
  static const Color _personalColour = AppColours.personalEvent;

  bool _checkedTasks = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // only do this once, and only load if the list is empty
    if (!_checkedTasks) {
      _checkedTasks = true;

      final taskData = Provider.of<TaskProvider>(context, listen: false);

      if (taskData.taskList.isEmpty) {
        taskData.loadTasks(context);
      }
    }
  }

  // Find tasks due on a particular date.
  List<Task> _tasksForDay(DateTime day, List<Task> tasks) {
    final helpers = Helpers();

    // skip anything hidden
    return tasks.where((task) {
      return task.visible == 'True' &&
          isSameDay(day, helpers.parseDate(task.duedate));
    }).toList();
  }

  // Create shapes for admin and personal tasks.
  Widget _sourceShape(bool admin, bool personal, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (admin)
            Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                color: _adminColour,
                shape: BoxShape.circle,
              ),
            ),

          if (personal)
            Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: size * (admin ? 0.55 : 0.70),
                height: size * (admin ? 0.55 : 0.70),
                color: _personalColour,
              ),
            ),
        ],
      ),
    );
  }

  // Display shapes on dates containing tasks.
  Widget? _eventDay(DateTime day, List<Task> tasks) {
    final events = _tasksForDay(day, tasks);

    if (events.isEmpty) return null;

    final admin = events.any((task) => !task.isPersonal);
    final personal = events.any((task) => task.isPersonal);

    final selected = isSameDay(day, _selectedDay);
    final today = isSameDay(day, DateTime.now());

    return Center(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected || today
                ? Theme.of(context).colorScheme.primary
                : AppColours.transparent,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _sourceShape(admin, personal, 32),
            Text(day.day.toString()),
          ],
        ),
      ),
    );
  }

  // Keep each legend shape next to its label.
  Widget _legendItem(bool admin, bool personal, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _sourceShape(admin, personal, 16),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }

  String _dateLabel(DateTime day) {
    return '${day.day}/${day.month}/${day.year}';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final taskData = Provider.of<TaskProvider>(context);

    final selectedTasks = _tasksForDay(_selectedDay, taskData.taskList);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: TableCalendar<Task>(
              firstDay: DateTime(2000, 1, 1),
              lastDay: DateTime(2100, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,

              availableCalendarFormats: const {
                CalendarFormat.month: 'Month',
                CalendarFormat.twoWeeks: '2 weeks',
                CalendarFormat.week: 'Week',
              },

              rowHeight: 48,

              headerStyle: const HeaderStyle(
                titleCentered: true,
                formatButtonShowsNext: false,
              ),

              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primary),
                ),
                todayTextStyle: TextStyle(color: primary),
                selectedDecoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(color: AppColours.surface),
              ),

              eventLoader: (day) {
                return _tasksForDay(day, taskData.taskList);
              },

              calendarBuilders: CalendarBuilders<Task>(
                // draw our own day cell so the shapes show instead of the default dots
                prioritizedBuilder: (context, day, focusedDay) {
                  return _eventDay(day, taskData.taskList);
                },
                // empty on purpose, stops the default marker dots going over our shapes
                markerBuilder: (context, day, events) {
                  return const SizedBox.shrink();
                },
              ),

              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },

              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },

              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },

              onPageChanged: (focusedDay) {
                // no setState needed here, just remember which month we're on
                _focusedDay = focusedDay;
              },
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _legendItem(true, false, 'Admin'),
              _legendItem(false, true, 'Personal'),
              _legendItem(true, true, 'Both'),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            'Tasks due on ${_dateLabel(_selectedDay)}',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          if (selectedTasks.isEmpty) const Text('No tasks due on this date.'),

          for (final task in selectedTasks)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.assignment,
                  color: Helpers().colourSelect(task),
                ),
                title: Text(task.title),
                subtitle: Text(
                  task.isPersonal ? 'Personal task' : 'Admin · ${task.course}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetails(task: task),
                    ),
                  );
                },
              ),
            ),
        ],
      ),

      bottomNavigationBar: const BottomBar(currentIndex: 2),
    );
  }
}
