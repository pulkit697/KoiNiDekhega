import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'firebase_service.dart';

class FirebaseStorageService {
  static Future<String> uploadFile(String filePath, String storagePath) async {
    try {
      final file = File(filePath);
      final ref = FirebaseService.storageRef.child(storagePath);
      
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw Exception('File upload failed: $e');
    }
  }

  static Future<void> deleteFile(String storagePath) async {
    try {
      final ref = FirebaseService.storageRef.child(storagePath);
      await ref.delete();
    } catch (e) {
      throw Exception('File deletion failed: $e');
    }
  }
}

