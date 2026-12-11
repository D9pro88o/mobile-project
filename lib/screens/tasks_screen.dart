import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/course.dart';
import '../models/task.dart';
import 'task_details_screen.dart';

enum TaskFilter { all, pending, done }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _db = DatabaseHelper.instance;

  List<Task> _tasks = [];
  List<Course> _courses = [];
  bool _loading = true;

  String _searchText = '';
  TaskFilter _filter = TaskFilter.all;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) setState(() => _loading = true);
    try {
      final courseRows = await _db.queryAll('courses');
      final taskRows = await _db.queryAll('tasks');
      if (!mounted) return;
      setState(() {
        _courses = courseRows.map((r) => Course.fromMap(r)).toList();
        _tasks = taskRows.map((r) => Task.fromMap(r)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Error loading data: $e');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _courseName(int courseId) {
    final course = _courses.firstWhere(
      (c) => c.id == courseId,
      orElse: () => Course(id: courseId, name: 'Unknown course', instructor: ''),
    );
    return course.name;
  }

  // Formats a DateTime as yyyy-MM-dd, zero-padded so the strings still sort
  // correctly as plain text (needed for the Home screen's "upcoming" check).
  String _formatDate(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  String _displayDate(String isoDate) {
    final d = DateTime.parse(isoDate);
    return '${d.day}/${d.month}/${d.year}';
  }

  List<Task> get _visibleTasks {
    return _tasks.where((t) {
      if (_filter == TaskFilter.pending && t.isDone) return false;
      if (_filter == TaskFilter.done && !t.isDone) return false;
      if (_searchText.trim().isEmpty) return true;
      return t.title.toLowerCase().contains(_searchText.trim().toLowerCase());
    }).toList();
  }

  Future<void> _toggleDone(Task task) async {
    final updated = Task(
      id: task.id,
      courseId: task.courseId,
      title: task.title,
      dueDate: task.dueDate,
      isDone: !task.isDone,
    );
    try {
      await _db.update('tasks', updated.toMap(), task.id!);
      await _loadData();
      _showMessage(updated.isDone ? 'Marked as done' : 'Marked as pending');
    } catch (e) {
      _showMessage('Error updating task: $e');
    }
  }

  Future<void> _showTaskDialog({Task? task}) async {
    // Refresh courses before opening the dialog, same pattern as the
    // Exams screen, so a newly added course shows up immediately.
    await _loadData();
    if (!mounted) return;

    if (_courses.isEmpty) {
      _showMessage('Please add a course first');
      return;
    }

    final result = await showDialog<Task>(
      context: context,
      builder: (context) => TaskDialog(task: task, courses: _courses),
    );

    if (!mounted || result == null) return;

    try {
      if (task == null) {
        await _db.insert('tasks', result.toMap());
      } else {
        await _db.update('tasks', result.toMap(), task.id!);
      }
      if (!mounted) return;
      await _loadData();
      if (!mounted) return;
      _showMessage(task == null ? 'Task added successfully' : 'Task updated successfully');
    } catch (e) {
      _showMessage('Error saving task: $e');
    }
  }

  Future<void> _confirmDelete(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await _db.delete('tasks', task.id!);
      if (!mounted) return;
      await _loadData();
      if (!mounted) return;
      _showMessage('Task deleted successfully');
    } catch (e) {
      _showMessage('Error deleting task: $e');
    }
  }

  Future<void> _openDetails(Task task) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailsScreen(
          task: task,
          courseName: _courseName(task.courseId),
        ),
      ),
    );
    // Details screen returns true if it changed or deleted the task.
    if (result == true) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleTasks;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search tasks',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _searchText = v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SegmentedButton<TaskFilter>(
                    segments: const [
                      ButtonSegment(value: TaskFilter.all, label: Text('All')),
                      ButtonSegment(value: TaskFilter.pending, label: Text('Pending')),
                      ButtonSegment(value: TaskFilter.done, label: Text('Done')),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (s) => setState(() => _filter = s.first),
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.task_outlined, size: 70, color: Colors.grey),
                              const SizedBox(height: 12),
                              Text(
                                _tasks.isEmpty ? 'No Tasks Yet' : 'No tasks match',
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(_tasks.isEmpty
                                  ? 'Press + to add your first task'
                                  : 'Try a different search or filter'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final task = visible[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Checkbox(
                                  value: task.isDone,
                                  onChanged: (_) => _toggleDone(task),
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Text(
                                    '${_courseName(task.courseId)}\nDue ${_displayDate(task.dueDate)}'),
                                isThreeLine: true,
                                onTap: () => _openDetails(task),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showTaskDialog(task: task);
                                    } else if (value == 'delete') {
                                      _confirmDelete(task);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(children: [
                                        Icon(Icons.edit),
                                        SizedBox(width: 8),
                                        Text('Edit'),
                                      ]),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('Delete'),
                                      ]),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

// Separate dialog widget, same pattern as the Exams screen's ExamDialog.
class TaskDialog extends StatefulWidget {
  final Task? task;
  final List<Course> courses;

  const TaskDialog({super.key, this.task, required this.courses});

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late TextEditingController titleController;
  late int selectedCourseId;
  late DateTime selectedDate;
  bool isDone = false;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task?.title ?? '');
    selectedCourseId = widget.task?.courseId ?? widget.courses.first.id!;
    selectedDate =
        widget.task == null ? DateTime.now() : DateTime.parse(widget.task!.dueDate);
    isDone = widget.task?.isDone ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Add New Task' : 'Edit Task'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title';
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
                    setState(() => selectedCourseId = value);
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
                    setState(() => selectedDate = pickedDate);
                  }
                },
                icon: const Icon(Icons.calendar_month),
                label: Text('Due ${_formatDate(selectedDate)}'),
              ),
              if (widget.task != null) ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: isDone,
                  onChanged: (v) => setState(() => isDone = v ?? false),
                  title: const Text('Mark as done'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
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

            final dueDate = '${selectedDate.year}-'
                '${selectedDate.month.toString().padLeft(2, '0')}-'
                '${selectedDate.day.toString().padLeft(2, '0')}';

            final newTask = Task(
              id: widget.task?.id,
              courseId: selectedCourseId,
              title: titleController.text.trim(),
              dueDate: dueDate,
              isDone: isDone,
            );

            Navigator.pop(context, newTask);
          },
          child: Text(widget.task == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
