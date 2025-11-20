class AssignmentModel {
  final String id;
  final String sectionId; // branch-year-section
  final String teacherId;
  final String teacherName;
  final String subject;
  final String title;
  final String description;
  final String? attachmentUrl;
  final String? attachmentName;
  final DateTime dueDate;
  final DateTime createdAt;
  final Map<String, DateTime> submissions; // studentId -> submission timestamp

  AssignmentModel({
    required this.id,
    required this.sectionId,
    required this.teacherId,
    required this.teacherName,
    required this.subject,
    required this.title,
    required this.description,
    this.attachmentUrl,
    this.attachmentName,
    required this.dueDate,
    required this.createdAt,
    required this.submissions,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sectionId': sectionId,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'subject': subject,
      'title': title,
      'description': description,
      'attachmentUrl': attachmentUrl,
      'attachmentName': attachmentName,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'submissions': submissions.map((key, value) => MapEntry(
        key,
        value.toIso8601String(),
      )),
    };
  }

  factory AssignmentModel.fromMap(Map<String, dynamic> map) {
    return AssignmentModel(
      id: map['id'] ?? '',
      sectionId: map['sectionId'] ?? '',
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      subject: map['subject'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      attachmentUrl: map['attachmentUrl'],
      attachmentName: map['attachmentName'],
      dueDate: DateTime.parse(map['dueDate'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      submissions: Map<String, DateTime>.from(
        (map['submissions'] as Map? ?? {}).map((key, value) => MapEntry(
          key.toString(),
          DateTime.parse(value.toString()),
        )),
      ),
    );
  }

  int get submissionCount => submissions.length;
  bool get isOverdue => DateTime.now().isAfter(dueDate);
  bool isSubmittedBy(String studentId) => submissions.containsKey(studentId);
}

