import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:ae2/Pages/admin_class_detail_page.dart';
import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';
import 'package:ae2/theme/app_colours.dart';

typedef _Deadline = ({SchoolClass schoolClass, Assignment assignment});

// Admin "Calendar" tab: assignment deadlines across all the admin's classes.
class AdminCalendarPage extends StatefulWidget {
  const AdminCalendarPage({super.key});

  @override
  State<AdminCalendarPage> createState() => _AdminCalendarPageState();
}

class _AdminCalendarPageState extends State<AdminCalendarPage> {
  late Future<AdminOverview> _overview = AdminApi.overview();
  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  void _reload() => setState(() => _overview = AdminApi.overview());

  // isSameDay so the time part of the date doesn't mess up the match
  List<_Deadline> _deadlinesOn(DateTime day, AdminOverview overview) => [
    for (final d in overview.deadlines)
      if (isSameDay(d.assignment.dueDate, day)) d,
  ];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          const LogoutButton(),
        ],
      ),

      body: AsyncBody<AdminOverview>(
        future: _overview,
        builder: (context, overview) {
          final selected = _deadlinesOn(_selectedDay, overview);

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: TableCalendar<_Deadline>(
                  firstDay: DateTime(2000),
                  lastDay: DateTime(2100, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _format,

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
                    selectedTextStyle: const TextStyle(
                      color: AppColours.surface,
                    ),
                  ),

                  eventLoader: (day) => _deadlinesOn(day, overview),

                  calendarBuilders: CalendarBuilders<_Deadline>(
                    // custom look for days with a deadline, filled circle instead of a dot
                    prioritizedBuilder: (context, day, focusedDay) {
                      if (_deadlinesOn(day, overview).isEmpty) {
                        return null;
                      }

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
                                  ? primary
                                  : AppColours.transparent,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: AppColours.adminEvent,
                                shape: BoxShape.circle,
                              ),
                              child: Center(child: Text(day.day.toString())),
                            ),
                          ),
                        ),
                      );
                    },

                    // hide the default marker dots since we colour the day itself
                    markerBuilder: (context, day, events) {
                      return const SizedBox.shrink();
                    },
                  ),

                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

                  onDaySelected: (selectedDay, focusedDay) => setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  }),

                  onFormatChanged: (format) => setState(() => _format = format),

                  // no setState here, the calendar redraws itself when swiping
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Due on ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              if (selected.isEmpty)
                const Text('No assignments due on this date.'),

              for (final d in selected)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.assignment,
                      color: AppColours.adminEvent,
                    ),
                    title: Text(d.assignment.title),
                    subtitle: Text(d.schoolClass.name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminClassDetailPage(schoolClass: d.schoolClass),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),

      bottomNavigationBar: const BottomBar.admin(currentIndex: 2),
    );
  }
}
