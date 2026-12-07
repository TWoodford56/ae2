import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/Pages/task_details.dart';
import 'package:ae2/helpers/helpers.dart';
import 'package:ae2/models/task.dart';
import 'package:ae2/providers/task_provider.dart';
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

  bool _checkedTasks = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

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

    return tasks.where((task) {
      return task.visible == 'True' &&
          isSameDay(day, helpers.parseDate(task.duedate));
    }).toList();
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
            color: Colors.white,
            elevation: 0,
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
              ),

              eventLoader: (day) {
                return _tasksForDay(day, taskData.taskList);
              },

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
                _focusedDay = focusedDay;
              },
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Tasks due on ${_dateLabel(_selectedDay)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 8),

          if (selectedTasks.isEmpty) const Text('No tasks due on this date.'),

          for (final task in selectedTasks)
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: Icon(
                  Icons.assignment,
                  color: Color(Helpers().colourSelect(task)),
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
