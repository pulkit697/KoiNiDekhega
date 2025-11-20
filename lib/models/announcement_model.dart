class AnnouncementModel {
  final String id;
  final String institutionId;
  final String? sectionId; // null for institution-wide
  final String authorId;
  final String authorName;
  final String authorRole; // 'admin' or 'teacher'
  final String title;
  final String message;
  final DateTime createdAt;
  final List<String> attachments;

  AnnouncementModel({
    required this.id,
    required this.institutionId,
    this.sectionId,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.attachments,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'institutionId': institutionId,
      'sectionId': sectionId,
      'authorId': authorId,
      'authorName': authorName,
      'authorRole': authorRole,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'attachments': attachments,
    };
  }

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    return AnnouncementModel(
      id: map['id'] ?? '',
      institutionId: map['institutionId'] ?? '',
      sectionId: map['sectionId'],
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorRole: map['authorRole'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      attachments: List<String>.from(map['attachments'] ?? []),
    );
  }
}

