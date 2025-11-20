import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../providers/teacher_provider.dart';
import '../../models/attendance_model.dart';
import '../../services/firebase_service.dart';

class AttendanceActiveScreen extends StatefulWidget {
  final String sessionId;
  final String classId;
  final String subject;

  const AttendanceActiveScreen({
    super.key,
    required this.sessionId,
    required this.classId,
    required this.subject,
  });

  @override
  State<AttendanceActiveScreen> createState() => _AttendanceActiveScreenState();
}

class _AttendanceActiveScreenState extends State<AttendanceActiveScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              _endSession();
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseService.attendance.doc(widget.sessionId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final session = AttendanceSession.fromMap({
            'id': widget.sessionId,
            ...data,
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: AppTheme.success.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.radio_button_checked,
                          color: AppTheme.success,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Attendance Session Active',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${session.presentCount} / ${session.totalCount} students marked',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Attendance Records',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (session.records.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No students have marked attendance yet',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: session.records.length,
                    itemBuilder: (context, index) {
                      final record = session.records.values.elementAt(index);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: record.isPresent
                            ? AppTheme.success.withOpacity(0.1)
                            : AppTheme.error.withOpacity(0.1),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: record.isPresent
                                ? AppTheme.success
                                : AppTheme.error,
                            child: Icon(
                              record.isPresent ? Icons.check : Icons.close,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            record.studentName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${record.timestamp.hour}:${record.timestamp.minute.toString().padLeft(2, '0')}',
                          ),
                          trailing: record.biometricVerified
                              ? const Icon(
                                  Icons.fingerprint,
                                  color: AppTheme.success,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _endSession() async {
    try {
      await FirebaseService.attendance.doc(widget.sessionId).update({
        'isActive': false,
      });
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}

