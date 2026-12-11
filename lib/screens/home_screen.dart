import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  '5',
                  Icons.pending_actions,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: buildCard(
                  context,
                  'Upcoming Exams',
                  '3',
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