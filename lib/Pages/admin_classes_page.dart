import 'package:flutter/material.dart';

import 'package:ae2/Pages/admin_class_detail_page.dart';
import 'package:ae2/components/async_body.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/components/logout_button.dart';
import 'package:ae2/models/admin_models.dart';
import 'package:ae2/services/admin_api.dart';

/// Admin "Tasks" tab: lists the classes the admin owns, for grading.
class AdminClassesPage extends StatefulWidget {
  const AdminClassesPage({super.key});

  @override
  State<AdminClassesPage> createState() => _AdminClassesPageState();
}

class _AdminClassesPageState extends State<AdminClassesPage> {
  late Future<List<SchoolClass>> _classes = AdminApi.myClasses();

  void _reload() => setState(() => _classes = AdminApi.myClasses());

  void _open(SchoolClass schoolClass) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminClassDetailPage(schoolClass: schoolClass),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My classes'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          const LogoutButton(),
        ],
      ),

      body: AsyncBody<List<SchoolClass>>(
        future: _classes,
        builder: (context, classes) {
          if (classes.isEmpty) {
            return const Center(child: Text('You do not own any classes yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: classes.length,
            itemBuilder: (context, index) => ClassCard(
              schoolClass: classes[index],
              onTap: () => _open(classes[index]),
            ),
          );
        },
      ),

      bottomNavigationBar: const BottomBar.admin(currentIndex: 1),
    );
  }
}

/// A tappable card summarising one class.
class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.schoolClass,
    required this.onTap,
    this.toMark,
  });

  final SchoolClass schoolClass;
  final VoidCallback onTap;

  /// When given, shows how many submissions are waiting to be marked.
  final int? toMark;

  @override
  Widget build(BuildContext context) {
    final size = schoolClass.students.length;
    final students = '$size student${size == 1 ? '' : 's'}';

    return Card(
      child: ListTile(
        leading: Icon(
          Icons.school,
          color: Theme.of(context).colorScheme.primary,
        ),

        title: Text(
          schoolClass.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Text(
          toMark == null ? students : '$students  |  $toMark to mark',
        ),

        trailing: const Icon(Icons.chevron_right),

        onTap: onTap,
      ),
    );
  }
}
