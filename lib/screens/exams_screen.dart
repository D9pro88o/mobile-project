
import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/course.dart';
import '../models/exam.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Course> courses = [];
  List<Exam> exams = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Load courses and exams from database
  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final courseRows = await _db.queryAll('courses');
      final examRows = await _db.queryAll('exams');

      final loadedCourses =
      courseRows.map((row) => Course.fromMap(row)).toList();

      final loadedExams =
      examRows.map((row) => Exam.fromMap(row)).toList();

      if (!mounted) return;

      setState(() {
        courses = loadedCourses;
        exams = loadedExams;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Error loading data: $e');
    }
  }

  String formatDate(String date) {
    final parsedDate = DateTime.parse(date);

    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }

  String getCourseName(int courseId) {
    final course = courses.firstWhere(
          (c) => c.id == courseId,
      orElse: () => Course(
        id: courseId,
        name: 'Unknown Course',
        instructor: '',
      ),
    );

    return course.name;
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Add or edit exam
  Future<void> showExamDialog({Exam? exam}) async {
    // Refresh courses before opening the dialog
    await loadData();

    if (!mounted) return;

    if (courses.isEmpty) {
      showMessage('Please add a course first');
      return;
    }

    final result = await showDialog<Exam>(
      context: context,
      builder: (context) {
        return ExamDialog(
          exam: exam,
          courses: courses,
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      if (exam == null) {
        await _db.insert('exams', result.toMap());
      } else {
        await _db.update('exams', result.toMap(), exam.id!);
      }

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      showMessage(
        exam == null
            ? 'Exam added successfully'
            : 'Exam updated successfully',
      );
    } catch (e) {
      showMessage('Error saving exam: $e');
    }
  }

  // Delete exam
  Future<void> deleteExam(Exam exam) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Exam'),
          content: Text(
            'Are you sure you want to delete "${exam.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await _db.delete('exams', exam.id!);

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      showMessage('Exam deleted successfully');
    } catch (e) {
      showMessage('Error deleting exam: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : exams.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No Exams Yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('Press + to add your first exam'),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: exams.length,
        itemBuilder: (context, index) {
          final exam = exams[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.school),
              ),
              title: Text(
                exam.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${getCourseName(exam.courseId)}\n'
                    '${formatDate(exam.examDate)}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showExamDialog(exam: exam);
                  } else if (value == 'delete') {
                    deleteExam(exam);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showExamDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Separate dialog widget
class ExamDialog extends StatefulWidget {
  final Exam? exam;
  final List<Course> courses;

  const ExamDialog({
    super.key,
    this.exam,
    required this.courses,
  });

  @override
  State<ExamDialog> createState() => _ExamDialogState();
}

class _ExamDialogState extends State<ExamDialog> {
  late TextEditingController nameController;

  late int selectedCourseId;
  late DateTime selectedDate;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.exam?.title ?? '',
    );

    selectedCourseId =
        widget.exam?.courseId ?? widget.courses.first.id!;

    selectedDate = widget.exam == null
        ? DateTime.now()
        : DateTime.parse(widget.exam!.examDate);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.exam == null ? 'Add New Exam' : 'Edit Exam',
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Exam Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter exam name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                initialValue: selectedCourseId,
                decoration: const InputDecoration(
                  labelText: 'Course',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                items: widget.courses.map((course) {
                  return DropdownMenuItem<int>(
                    value: course.id!,
                    child: Text(course.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCourseId = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );

                  if (pickedDate != null && mounted) {
                    setState(() {
                      selectedDate = pickedDate;
                    });
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(formatDate(selectedDate)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            final examDate =
                '${selectedDate.year}-'
                '${selectedDate.month.toString().padLeft(2, '0')}-'
                '${selectedDate.day.toString().padLeft(2, '0')}';

            final newExam = Exam(
              id: widget.exam?.id,
              courseId: selectedCourseId,
              title: nameController.text.trim(),
              examDate: examDate,
            );

            Navigator.pop(context, newExam);
          },
          child: Text(
            widget.exam == null ? 'Add' : 'Save',
          ),
        ),
      ],
    );
  }
}
