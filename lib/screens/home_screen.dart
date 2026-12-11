import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/exam.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool isLoading = true;
  int pendingTaskCount = 0;
  int upcomingExamCount = 0;

  @override
  void initState() {
    super.initState();
    loadCounts();
  }

  // Lets the bottom navigation refresh these counts whenever the Home
  // tab is selected again, since tasks/exams may have changed elsewhere.
  Future<void> refresh() => loadCounts();

  String _today() {
    final now = DateTime.now();
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    return '${now.year}-$mm-$dd';
  }

  Future<void> loadCounts() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final taskRows = await _db.queryAll('tasks');
      final examRows = await _db.queryAll('exams');

      final tasks = taskRows.map((row) => Task.fromMap(row)).toList();
      final exams = examRows.map((row) => Exam.fromMap(row)).toList();
      final today = _today();

      if (!mounted) return;

      setState(() {
        pendingTaskCount = tasks.where((t) => !t.isDone).length;
        // Plain yyyy-MM-dd strings compare correctly as text as long as
        // they're always zero-padded, so this counts today or later.
        upcomingExamCount =
            exams.where((e) => e.examDate.compareTo(today) >= 0).length;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: loadCounts,
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Welcome to Study Planner!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: buildCard(
                        context,
                        'Pending Tasks',
                        '$pendingTaskCount',
                        Icons.pending_actions,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: buildCard(
                        context,
                        'Upcoming Exams',
                        '$upcomingExamCount',
                        Icons.school,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                Text(
                  'Quick Overview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 10),

                const Card(
                  child: ListTile(
                    leading: Icon(Icons.book),
                    title: Text('Study Planner'),
                    subtitle: Text('Manage your courses, tasks and exams.'),
                  ),
                ),
              ],
            ),
    );
  }

  Widget buildCard(
      BuildContext context,
      String title,
      String count,
      IconData icon,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 35),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
