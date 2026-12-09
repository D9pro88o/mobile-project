class Exam {
  final int? id;
  final int courseId;
  final String title;
  final String examDate;

  Exam({this.id, required this.courseId, required this.title, required this.examDate});

  Map<String, dynamic> toMap() => {
    'id': id,
    'course_id': courseId,
    'title': title,
    'exam_date': examDate,
  };

  factory Exam.fromMap(Map<String, dynamic> map) => Exam(
    id: map['id'] as int,
    courseId: map['course_id'] as int,
    title: map['title'] as String,
    examDate: map['exam_date'] as String,
  );
}