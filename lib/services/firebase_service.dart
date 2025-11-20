import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_functions/firebase_functions.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseFunctions _functions = FirebaseFunctions.instance;

  // Firestore collections
  static CollectionReference get institutions => _firestore.collection('institutions');
  static CollectionReference get teachers => _firestore.collection('teachers');
  static CollectionReference get students => _firestore.collection('students');
  static CollectionReference get timetable => _firestore.collection('timetable');
  static CollectionReference get attendance => _firestore.collection('attendance');
  static CollectionReference get assignments => _firestore.collection('assignments');
  static CollectionReference get announcements => _firestore.collection('announcements');
  static CollectionReference get inviteLinks => _firestore.collection('inviteLinks');

  // Storage references
  static Reference get storageRef => _storage.ref();

  // Cloud Functions
  static HttpsCallable get generateInviteLink => _functions.httpsCallable('generateInviteLink');
  static HttpsCallable get validateInviteLink => _functions.httpsCallable('validateInviteLink');
  static HttpsCallable get checkGeofence => _functions.httpsCallable('checkGeofence');
  static HttpsCallable get triggerAttendanceNotification => 
      _functions.httpsCallable('triggerAttendanceNotification');
}

