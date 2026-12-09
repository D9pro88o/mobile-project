class Course {
  final int? id;
  final String name;
  final String instructor;

  Course({this.id, required this.name, required this.instructor});

  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'instructor': instructor};

  factory Course.fromMap(Map<String, dynamic> map) => Course(
    id: map['id'] as int,
    name: map['name'] as String,
    instructor: map['instructor'] as String,
  );
}