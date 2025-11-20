class TeacherModel {
  final String id;
  final String institutionId;
  final String email;
  final String name;
  final List<String> subjects;
  final Map<String, dynamic> schedule; // Day-wise schedule
  final bool isApproved;
  final DateTime createdAt;

  TeacherModel({
    required this.id,
    required this.institutionId,
    required this.email,
    required this.name,
    required this.subjects,
    required this.schedule,
    this.isApproved = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'institutionId': institutionId,
      'email': email,
      'name': name,
      'subjects': subjects,
      'schedule': schedule,
      'isApproved': isApproved,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      id: map['id'] ?? '',
      institutionId: map['institutionId'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      subjects: List<String>.from(map['subjects'] ?? []),
      schedule: Map<String, dynamic>.from(map['schedule'] ?? {}),
      isApproved: map['isApproved'] ?? false,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

