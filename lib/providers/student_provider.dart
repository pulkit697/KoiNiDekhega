import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';
import '../models/timetable_model.dart';
import '../models/attendance_model.dart';
import '../models/assignment_model.dart';
import '../services/firebase_service.dart';

class StudentProvider with ChangeNotifier {
  StudentModel? _student;
  TimetableModel? _timetable;
  Map<String, List<AttendanceSession>> _attendanceHistory = {};
  List<AssignmentModel> _assignments = [];
  bool _isLoading = false;

  StudentModel? get student => _student;
  TimetableModel? get timetable => _timetable;
  Map<String, List<AttendanceSession>> get attendanceHistory => _attendanceHistory;
  List<AssignmentModel> get assignments => _assignments;
  bool get isLoading => _isLoading;

  void setStudent(StudentModel student) {
    _student = student;
    loadTimetable();
    loadAttendanceHistory();
    loadAssignments();
  }

  Future<void> loadTimetable() async {
    if (_student == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final query = await FirebaseService.timetable
          .where('institutionId', isEqualTo: _student!.institutionId)
          .where('branch', isEqualTo: _student!.branch)
          .where('year', isEqualTo: _student!.year)
          .where('section', isEqualTo: _student!.section)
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

  Stream<TimetableModel?> getTimetableStream() {
    if (_student == null) {
      return Stream.value(null);
    }

    return FirebaseService.timetable
        .where('institutionId', isEqualTo: _student!.institutionId)
        .where('branch', isEqualTo: _student!.branch)
        .where('year', isEqualTo: _student!.year)
        .where('section', isEqualTo: _student!.section)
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

  Future<void> loadAttendanceHistory() async {
    if (_student == null) return;

    try {
      final classId = '${_student!.branch}-${_student!.year}-${_student!.section}';
      final query = await FirebaseService.attendance
          .where('classId', isEqualTo: classId)
          .orderBy('date', descending: true)
          .get();

      final sessions = query.docs
          .map((doc) => AttendanceSession.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();

      // Group by subject
      _attendanceHistory = {};
      for (var session in sessions) {
        if (!_attendanceHistory.containsKey(session.subject)) {
          _attendanceHistory[session.subject] = [];
        }
        _attendanceHistory[session.subject]!.add(session);
      }

      notifyListeners();
    } catch (e) {
      print('Error loading attendance history: $e');
    }
  }

  Map<String, double> getAttendancePercentages() {
    final percentages = <String, double>{};

    for (var entry in _attendanceHistory.entries) {
      final subject = entry.key;
      final sessions = entry.value;
      
      int presentCount = 0;
      int totalCount = sessions.length;

      for (var session in sessions) {
        if (session.records.containsKey(_student?.id)) {
          final record = session.records[_student!.id]!;
          if (record.isPresent) {
            presentCount++;
          }
        }
      }

      percentages[subject] = totalCount > 0 ? (presentCount / totalCount) * 100 : 0;
    }

    return percentages;
  }

  Future<void> markAttendance(
    String sessionId,
    bool isPresent,
  ) async {
    if (_student == null) return;

    try {
      final record = AttendanceRecord(
        studentId: _student!.id,
        studentName: _student!.name,
        isPresent: isPresent,
        timestamp: DateTime.now(),
        biometricVerified: true,
      );

      await FirebaseService.attendance.doc(sessionId).update({
        'records.${_student!.id}': record.toMap(),
      });

      await loadAttendanceHistory();
    } catch (e) {
      throw Exception('Failed to mark attendance: $e');
    }
  }

  Future<void> updateInterests(List<String> interests) async {
    if (_student == null) return;

    try {
      await FirebaseService.students.doc(_student!.id).update({
        'interests': interests,
      });
      _student = StudentModel(
        id: _student!.id,
        institutionId: _student!.institutionId,
        branch: _student!.branch,
        year: _student!.year,
        section: _student!.section,
        email: _student!.email,
        name: _student!.name,
        interests: interests,
        achievements: _student!.achievements,
        createdAt: _student!.createdAt,
      );
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to update interests: $e');
    }
  }

  Future<void> addAchievement(Map<String, dynamic> achievement) async {
    if (_student == null) return;

    try {
      final achievements = List<Map<String, dynamic>>.from(_student!.achievements);
      achievements.add(achievement);

      await FirebaseService.students.doc(_student!.id).update({
        'achievements': achievements,
      });

      _student = StudentModel(
        id: _student!.id,
        institutionId: _student!.institutionId,
        branch: _student!.branch,
        year: _student!.year,
        section: _student!.section,
        email: _student!.email,
        name: _student!.name,
        interests: _student!.interests,
        achievements: achievements,
        createdAt: _student!.createdAt,
      );
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to add achievement: $e');
    }
  }

  Future<void> loadAssignments() async {
    if (_student == null) return;

    try {
      final classId = '${_student!.branch}-${_student!.year}-${_student!.section}';
      final query = await FirebaseService.assignments
          .where('sectionId', isEqualTo: classId)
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

  Future<void> submitAssignment(String assignmentId) async {
    if (_student == null) return;

    try {
      await FirebaseService.assignments.doc(assignmentId).update({
        'submissions.${_student!.id}': DateTime.now().toIso8601String(),
      });
      await loadAssignments();
    } catch (e) {
      throw Exception('Failed to submit assignment: $e');
    }
  }
}

