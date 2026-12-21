class Student {
  final int? id;
  final String registerNo;
  final String name;
  final String department;
  final String year;
  final String email;
  final String phone;
  final String createdAt;

  const Student({
    this.id,
    required this.registerNo,
    required this.name,
    required this.department,
    required this.year,
    required this.email,
    required this.phone,
    required this.createdAt,
  });

  Student copyWith({
    int? id,
    String? registerNo,
    String? name,
    String? department,
    String? year,
    String? email,
    String? phone,
    String? createdAt,
  }) {
    return Student(
      id: id ?? this.id,
      registerNo: registerNo ?? this.registerNo,
      name: name ?? this.name,
      department: department ?? this.department,
      year: year ?? this.year,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'register_no': registerNo,
      'name': name,
      'department': department,
      'year': year,
      'email': email,
      'phone': phone,
      'created_at': createdAt,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      registerNo: map['register_no'] as String,
      name: map['name'] as String,
      department: map['department'] as String,
      year: map['year'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
