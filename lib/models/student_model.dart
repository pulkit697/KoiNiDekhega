class StudentModel {
  final String id;
  final String institutionId;
  final String branch;
  final String year;
  final String section;
  final String email;
  final String name;
  final List<String> interests;
  final List<Map<String, dynamic>> achievements;
  final DateTime createdAt;

  StudentModel({
    required this.id,
    required this.institutionId,
    required this.branch,
    required this.year,
    required this.section,
    required this.email,
    required this.name,
    required this.interests,
    required this.achievements,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'institutionId': institutionId,
      'branch': branch,
      'year': year,
      'section': section,
      'email': email,
      'name': name,
      'interests': interests,
      'achievements': achievements,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] ?? '',
      institutionId: map['institutionId'] ?? '',
      branch: map['branch'] ?? '',
      year: map['year'] ?? '',
      section: map['section'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      interests: List<String>.from(map['interests'] ?? []),
      achievements: List<Map<String, dynamic>>.from(map['achievements'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

