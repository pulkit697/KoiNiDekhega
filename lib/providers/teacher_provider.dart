import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/timetable_model.dart';
import '../models/attendance_model.dart';
import '../models/assignment_model.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';

class TeacherProvider with ChangeNotifier {
  String? _teacherId;
  String? _institutionId;
  TimetableModel? _timetable;
  List<AttendanceSession> _attendanceSessions = [];
  List<AssignmentModel> _assignments = [];
  bool _isLoading = false;

  String? get teacherId => _teacherId;
  TimetableModel? get timetable => _timetable;
  List<AttendanceSession> get attendanceSessions => _attendanceSessions;
  List<AssignmentModel> get assignments => _assignments;
  bool get isLoading => _isLoading;

  void setTeacherId(String id, String institutionId) {
    _teacherId = id;
    _institutionId = institutionId;
  }

  Future<void> loadTimetable(String branch, String year, String section) async {
    _isLoading = true;
    notifyListeners();

    try {
      final query = await FirebaseService.timetable
          .where('institutionId', isEqualTo: _institutionId)
          .where('branch', isEqualTo: branch)
          .where('year', isEqualTo: year)
          .where('section', isEqualTo: section)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        _timetable = TimetableModel.fromMap({
          'id': query.docs.first.id,
          ...query.docs.first.data() as Map<String, dynamic>,
        });
      }
    } catch (e) {
      print('Error loading timetable: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<TimetableModel?> getTimetableStream(String branch, String year, String section) {
    return FirebaseService.timetable
        .where('institutionId', isEqualTo: _institutionId)
        .where('branch', isEqualTo: branch)
        .where('year', isEqualTo: year)
        .where('section', isEqualTo: section)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return TimetableModel.fromMap({
          'id': snapshot.docs.first.id,
          ...snapshot.docs.first.data() as Map<String, dynamic>,
        });
      }
      return null;
    });
  }

  Future<void> cancelClass(String day, int periodIndex, String reason) async {
    if (_timetable == null) return;

    try {
      final schedule = Map<String, List<Period>>.from(_timetable!.schedule);
      if (schedule.containsKey(day) && periodIndex < schedule[day]!.length) {
        final period = schedule[day]![periodIndex];
        schedule[day]![periodIndex] = Period(
          subject: period.subject,
          teacherId: period.teacherId,
          teacherName: period.teacherName,
          startTime: period.startTime,
          endTime: period.endTime,
          room: period.room,
          isCancelled: true,
          cancellationReason: reason,
        );

        await FirebaseService.timetable.doc(_timetable!.id).update({
          'schedule': schedule.map((key, value) => MapEntry(
                key,
                value.map((p) => p.toMap()).toList(),
              )),
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Failed to cancel class: $e');
    }
  }

  Future<String> startAttendanceSession({
    required String classId,
    required String subject,
    required String period,
    required double latitude,
    required double longitude,
    double radius = 100.0, // meters
  }) async {
    try {
      final session = AttendanceSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        classId: classId,
        subject: subject,
        teacherId: _teacherId!,
        date: DateTime.now(),
        period: period,
        records: {},
        isActive: true,
        geofenceLatitude: latitude,
        geofenceLongitude: longitude,
        geofenceRadius: radius,
      );

      await FirebaseService.attendance.doc(session.id).set(session.toMap());

      // Trigger notification via Cloud Function
      await FirebaseService.triggerAttendanceNotification.call({
        'sessionId': session.id,
        'classId': classId,
        'latitude': latitude,
        'longitude': longitude,
        'radius': radius,
      });

      return session.id;
    } catch (e) {
      throw Exception('Failed to start attendance session: $e');
    }
  }

  Future<void> markStudentAttendance(
    String sessionId,
    String studentId,
    String studentName,
    bool isPresent,
  ) async {
    try {
      final record = AttendanceRecord(
        studentId: studentId,
        studentName: studentName,
        isPresent: isPresent,
        timestamp: DateTime.now(),
        biometricVerified: true,
      );

      await FirebaseService.attendance.doc(sessionId).update({
        'records.$studentId': record.toMap(),
      });
    } catch (e) {
      throw Exception('Failed to mark attendance: $e');
    }
  }

  Future<void> createAssignment(AssignmentModel assignment) async {
    try {
      await FirebaseService.assignments.doc(assignment.id).set(assignment.toMap());
      await loadAssignments();
    } catch (e) {
      throw Exception('Failed to create assignment: $e');
    }
  }

  Future<void> loadAssignments() async {
    try {
      final query = await FirebaseService.assignments
          .where('teacherId', isEqualTo: _teacherId)
          .orderBy('createdAt', descending: true)
          .get();

      _assignments = query.docs
          .map((doc) => AssignmentModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error loading assignments: $e');
    }
  }
}

