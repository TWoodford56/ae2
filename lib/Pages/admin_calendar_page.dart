import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:ae2/Pages/admin_class_detail_page.dart';
import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

typedef _Deadline = ({SchoolClass schoolClass, Assignment assignment});

/// Admin "Calendar" tab: assignment deadlines across all the admin's classes.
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

  List<_Deadline> _deadlinesOn(DateTime day, AdminOverview overview) => [
    for (final d in overview.deadlines)
      if (isSameDay(d.assignment.dueDate, day)) d,
  ];

  @override
  Widget build(BuildContext context) {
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
                elevation: 0,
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
                  headerStyle: const HeaderStyle(
                    titleCentered: true,
                    formatButtonShowsNext: false,
                  ),
                  eventLoader: (day) => _deadlinesOn(day, overview),
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) => setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  }),
                  onFormatChanged: (format) => setState(() => _format = format),
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Due on ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (selected.isEmpty)
                const Text('No assignments due on this date.'),
              for (final d in selected)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment),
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
