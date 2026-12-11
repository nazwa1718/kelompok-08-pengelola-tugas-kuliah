class SubjectModel {
  final int? id;
  final String name;
  final String lecturer;

  SubjectModel({
    this.id,
    required this.name,
    required this.lecturer,
  });

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      lecturer: map['lecturer'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'lecturer': lecturer,
    };
  }
}