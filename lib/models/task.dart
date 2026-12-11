class TaskModel {
  final int? id;
  final int subjectId;
  final String title;
  final String? description;
  final DateTime deadline;
  final bool isCompleted;

  TaskModel({
    this.id,
    required this.subjectId,
    required this.title,
    this.description,
    required this.deadline,
    this.isCompleted = false,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      subjectId: map['subject_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      deadline: DateTime.parse(map['deadline'] as String),
      isCompleted: (map['status'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject_id': subjectId,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'status': isCompleted ? 1 : 0,
    };
  }
}
