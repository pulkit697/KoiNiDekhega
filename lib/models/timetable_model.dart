class Period {
  final String subject;
  final String teacherId;
  final String teacherName;
  final String startTime;
  final String endTime;
  final String? room;
  final bool isCancelled;
  final String? cancellationReason;

  Period({
    required this.subject,
    required this.teacherId,
    required this.teacherName,
    required this.startTime,
    required this.endTime,
    this.room,
    this.isCancelled = false,
    this.cancellationReason,
  });

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
      'isCancelled': isCancelled,
      'cancellationReason': cancellationReason,
    };
  }

  factory Period.fromMap(Map<String, dynamic> map) {
    return Period(
      subject: map['subject'] ?? '',
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      room: map['room'],
      isCancelled: map['isCancelled'] ?? false,
      cancellationReason: map['cancellationReason'],
    );
  }
}

class TimetableModel {
  final String id;
  final String institutionId;
  final String branch;
  final String year;
  final String section;
  final Map<String, List<Period>> schedule; // Day -> List of Periods
  final DateTime lastUpdated;

  TimetableModel({
    required this.id,
    required this.institutionId,
    required this.branch,
    required this.year,
    required this.section,
    required this.schedule,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'institutionId': institutionId,
      'branch': branch,
      'year': year,
      'section': section,
      'schedule': schedule.map((key, value) => MapEntry(
        key,
        value.map((period) => period.toMap()).toList(),
      )),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory TimetableModel.fromMap(Map<String, dynamic> map) {
    final scheduleMap = Map<String, List<Period>>.from(
      (map['schedule'] as Map? ?? {}).map((key, value) => MapEntry(
        key.toString(),
        (value as List?)
            ?.map((p) => Period.fromMap(Map<String, dynamic>.from(p)))
            .toList() ?? [],
      )),
    );

    return TimetableModel(
      id: map['id'] ?? '',
      institutionId: map['institutionId'] ?? '',
      branch: map['branch'] ?? '',
      year: map['year'] ?? '',
      section: map['section'] ?? '',
      schedule: scheduleMap,
      lastUpdated: DateTime.parse(map['lastUpdated'] ?? DateTime.now().toIso8601String()),
    );
  }
}

