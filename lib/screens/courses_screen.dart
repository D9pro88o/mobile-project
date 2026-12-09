import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/course.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final _db = DatabaseHelper.instance;
  List<Course> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final rows = await _db.queryAll('courses');
    setState(() {
      _courses = rows.map((r) => Course.fromMap(r)).toList();
    });
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _showCourseDialog({Course? course}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: course?.name ?? '');
    final instructorCtrl =
    TextEditingController(text: course?.instructor ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(course == null ? 'Add Course' : 'Edit Course'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Course name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a course name'
                    : null,
              ),
              TextFormField(
                controller: instructorCtrl,
                decoration: const InputDecoration(labelText: 'Instructor'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter the instructor name'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final saved = Course(
                id: course?.id,
                name: nameCtrl.text.trim(),
                instructor: instructorCtrl.text.trim(),
              );
              if (course == null) {
                await _db.insert('courses', saved.toMap());
              } else {
                await _db.update('courses', saved.toMap(), course.id!);
              }
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              await _loadCourses();
              _showMessage(course == null ? 'Course added' : 'Course updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Course course) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text(
            '"${course.name}" and all its tasks and exams will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _db.delete('courses', course.id!);
      await _loadCourses();
      _showMessage('Course deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseDialog(),
        child: const Icon(Icons.add),
      ),
      body: _courses.isEmpty
      // EMPTY STATE
          ? const Center(child: Text('No courses yet. Tap + to add one.'))
          : ListView.builder(
        itemCount: _courses.length,
        itemBuilder: (context, index) {
          final course = _courses[index];
          return Card(
            child: ListTile(
              title: Text(course.name),
              subtitle: Text(course.instructor),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showCourseDialog(course: course),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _confirmDelete(course),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}