class CampusRecord {
  final int? id;
  final String category;
  final String title;
  final String description;
  final String studentRegNo;
  final String status;
  final String createdAt;

  const CampusRecord({
    this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.studentRegNo,
    required this.status,
    required this.createdAt,
  });

  CampusRecord copyWith({
    int? id,
    String? category,
    String? title,
    String? description,
    String? studentRegNo,
    String? status,
    String? createdAt,
  }) {
    return CampusRecord(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      studentRegNo: studentRegNo ?? this.studentRegNo,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category': category,
      'title': title,
      'description': description,
      'student_reg_no': studentRegNo,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory CampusRecord.fromMap(Map<String, dynamic> map) {
    return CampusRecord(
      id: map['id'] as int?,
      category: map['category'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      studentRegNo: map['student_reg_no'] as String,
      status: map['status'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
