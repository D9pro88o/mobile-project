import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/task.dart';

/// Shows the details of a single task, passed in from the Tasks list.
/// Pops back with `true` if the task was changed (toggled or deleted),
/// so the list screen knows to reload.
class TaskDetailsScreen extends StatefulWidget {
  final Task task;
  final String courseName;

  const TaskDetailsScreen({
    super.key,
    required this.task,
    required this.courseName,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final _db = DatabaseHelper.instance;
  late Task _task;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _displayDate(String isoDate) {
    final d = DateTime.parse(isoDate);
    return '${d.day}/${d.month}/${d.year}';
  }

  Future<void> _toggleDone() async {
    final updated = Task(
      id: _task.id,
      courseId: _task.courseId,
      title: _task.title,
      dueDate: _task.dueDate,
      isDone: !_task.isDone,
    );
    try {
      await _db.update('tasks', updated.toMap(), _task.id!);
      setState(() {
        _task = updated;
        _changed = true;
      });
      _showMessage(_task.isDone ? 'Marked as done' : 'Marked as pending');
    } catch (e) {
      _showMessage('Error updating task: $e');
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${_task.title}"?'),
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
      await _db.delete('tasks', _task.id!);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Error deleting task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _changed);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_task.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.book_outlined),
                  const SizedBox(width: 8),
                  Text(widget.courseName),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.event),
                  const SizedBox(width: 8),
                  Text('Due ${_displayDate(_task.dueDate)}'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(_task.isDone ? Icons.check_circle : Icons.pending),
                  const SizedBox(width: 8),
                  Text(_task.isDone ? 'Done' : 'Pending'),
                ],
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: _toggleDone,
                    icon: Icon(_task.isDone ? Icons.undo : Icons.check),
                    label: Text(_task.isDone ? 'Mark as Pending' : 'Mark as Done'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _confirmDelete,
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
