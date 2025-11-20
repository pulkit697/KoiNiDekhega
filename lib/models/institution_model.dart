class InstitutionModel {
  final String id;
  final String name;
  final String code;
  final String location;
  final String adminId;
  final List<String> branches;
  final DateTime createdAt;

  InstitutionModel({
    required this.id,
    required this.name,
    required this.code,
    required this.location,
    required this.adminId,
    required this.branches,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'location': location,
      'adminId': adminId,
      'branches': branches,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory InstitutionModel.fromMap(Map<String, dynamic> map) {
    return InstitutionModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      location: map['location'] ?? '',
      adminId: map['adminId'] ?? '',
      branches: List<String>.from(map['branches'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

