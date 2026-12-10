import 'package:flutter/material.dart';

import 'package:ae2/Pages/admin_class_detail_page.dart';
import 'package:ae2/Pages/admin_classes_page.dart' show ClassCard;
import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

// Admin "Home" tab: totals across all classes and what needs marking.
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  // one fetch for the whole page, refresh button just swaps it for a new one
  late Future<AdminOverview> _overview = AdminApi.overview();

  void _reload() => setState(() => _overview = AdminApi.overview());

  void _open(SchoolClass schoolClass) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminClassDetailPage(schoolClass: schoolClass),
      ),
    ).then((_) => _reload()); // Grades may have changed.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          const LogoutButton(),
        ],
      ),

      body: AsyncBody<AdminOverview>(
        future: _overview,
        builder: (context, overview) {
          // only show classes that actually have stuff waiting to be marked
          final needsMarking = [
            for (final c in overview.classes)
              if (overview.toMarkFor(c) > 0) c,
          ];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _StatTile('Classes', overview.classes.length),
                  _StatTile('Students', overview.studentCount),
                ],
              ),

              Row(
                children: [
                  _StatTile('Assignments', overview.assignmentCount),
                  _StatTile('To mark', overview.toMarkCount),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                'Needs marking',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              if (needsMarking.isEmpty) const Text('All caught up.'),

              for (final c in needsMarking)
                ClassCard(
                  schoolClass: c,
                  toMark: overview.toMarkFor(c),
                  onTap: () => _open(c),
                ),
            ],
          );
        },
      ),

      bottomNavigationBar: const BottomBar.admin(currentIndex: 0),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
