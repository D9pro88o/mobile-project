class Task {
  final int? id;
  final int courseId;
  final String title;
  final String dueDate;
  final bool isDone;

  Task({
    this.id,
    required this.courseId,
    required this.title,
    required this.dueDate,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'course_id': courseId,
    'title': title,
    'due_date': dueDate,
    'is_done': isDone ? 1 : 0,
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    id: map['id'] as int,
    courseId: map['course_id'] as int,
    title: map['title'] as String,
    dueDate: map['due_date'] as String,
    isDone: map['is_done'] == 1,
  );
}