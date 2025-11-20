class AttendanceRecord {
  final String studentId;
  final String studentName;
  final bool isPresent;
  final DateTime timestamp;
  final String? location;
  final bool biometricVerified;

  AttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.isPresent,
    required this.timestamp,
    this.location,
    this.biometricVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'isPresent': isPresent,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'biometricVerified': biometricVerified,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      isPresent: map['isPresent'] ?? true,
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      location: map['location'],
      biometricVerified: map['biometricVerified'] ?? false,
    );
  }
}

class AttendanceSession {
  final String id;
  final String classId; // branch-year-section
  final String subject;
  final String teacherId;
  final DateTime date;
  final String period;
  final Map<String, AttendanceRecord> records;
  final bool isActive;
  final double? geofenceLatitude;
  final double? geofenceLongitude;
  final double? geofenceRadius; // in meters

  AttendanceSession({
    required this.id,
    required this.classId,
    required this.subject,
    required this.teacherId,
    required this.date,
    required this.period,
    required this.records,
    this.isActive = true,
    this.geofenceLatitude,
    this.geofenceLongitude,
    this.geofenceRadius,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'subject': subject,
      'teacherId': teacherId,
      'date': date.toIso8601String(),
      'period': period,
      'records': records.map((key, value) => MapEntry(key, value.toMap())),
      'isActive': isActive,
      'geofenceLatitude': geofenceLatitude,
      'geofenceLongitude': geofenceLongitude,
      'geofenceRadius': geofenceRadius,
    };
  }

  factory AttendanceSession.fromMap(Map<String, dynamic> map) {
    return AttendanceSession(
      id: map['id'] ?? '',
      classId: map['classId'] ?? '',
      subject: map['subject'] ?? '',
      teacherId: map['teacherId'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      period: map['period'] ?? '',
      records: Map<String, AttendanceRecord>.from(
        (map['records'] as Map? ?? {}).map((key, value) => MapEntry(
          key.toString(),
          AttendanceRecord.fromMap(Map<String, dynamic>.from(value)),
        )),
      ),
      isActive: map['isActive'] ?? true,
      geofenceLatitude: map['geofenceLatitude']?.toDouble(),
      geofenceLongitude: map['geofenceLongitude']?.toDouble(),
      geofenceRadius: map['geofenceRadius']?.toDouble(),
    );
  }

  int get presentCount => records.values.where((r) => r.isPresent).length;
  int get totalCount => records.length;
  double get attendancePercentage => totalCount > 0 ? (presentCount / totalCount) * 100 : 0;
}

