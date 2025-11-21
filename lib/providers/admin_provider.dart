import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/institution_model.dart';
import '../models/teacher_model.dart';
import '../services/firebase_service.dart';

class AdminProvider with ChangeNotifier {
  InstitutionModel? _institution;
  List<TeacherModel> _teachers = [];
  bool _isLoading = false;

  InstitutionModel? get institution => _institution;
  List<TeacherModel> get teachers => _teachers;
  bool get isLoading => _isLoading;

  Future<void> loadInstitution(String adminId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final query = await FirebaseService.institutions
          .where('adminId', isEqualTo: adminId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        _institution = InstitutionModel.fromMap({
          'id': query.docs.first.id,
          ...query.docs.first.data() as Map<String, dynamic>,
        });
      }
    } catch (e) {
      print('Error loading institution: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> createInstitution(InstitutionModel institution) async {
    _isLoading = true;
    notifyListeners();

    try {
      final docRef = await FirebaseService.institutions.add(institution.toMap());
      _institution = institution;
      _isLoading = false;
      notifyListeners();
      return docRef.id;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      throw e;
    }
  }

  Future<String> generateInviteLink(String role) async {
    try {
      final result = await FirebaseService.generateInviteLink.call({
        'institutionId': _institution?.id,
        'role': role,
      });
      return result.data['inviteLink'];
    } catch (e) {
      throw Exception('Failed to generate invite link: $e');
    }
  }

  Future<void> approveTeacher(String teacherId) async {
    try {
      await FirebaseService.teachers.doc(teacherId).update({'isApproved': true});
      await loadTeachers();
    } catch (e) {
      throw Exception('Failed to approve teacher: $e');
    }
  }

  Future<void> loadTeachers() async {
    if (_institution == null) return;

    try {
      final query = await FirebaseService.teachers
          .where('institutionId', isEqualTo: _institution!.id)
          .get();

      _teachers = query.docs
          .map((doc) => TeacherModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error loading teachers: $e');
    }
  }

  Stream<QuerySnapshot> getAttendanceStats(String classId) {
    return FirebaseService.attendance
        .where('classId', isEqualTo: classId)
        .snapshots();
  }
}

