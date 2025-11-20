import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../theme/app_theme.dart';
import '../../providers/student_provider.dart';
import '../../models/attendance_model.dart';
import '../../services/location_service.dart';
import '../../services/biometric_service.dart';
import '../../services/firebase_service.dart';
import 'attendance_mark_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
    _setupNotifications();
    _loadAttendanceHistory();
  }

  void _setupNotifications() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.data['type'] == 'attendance') {
        _handleAttendanceNotification(message);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['type'] == 'attendance') {
        _handleAttendanceNotification(message);
      }
    });
  }

  void _handleAttendanceNotification(RemoteMessage message) {
    final sessionId = message.data['sessionId'];
    final classId = message.data['classId'];
    final latitude = double.parse(message.data['latitude']);
    final longitude = double.parse(message.data['longitude']);
    final radius = double.parse(message.data['radius']);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttendanceMarkScreen(
          sessionId: sessionId,
          classId: classId,
          geofenceLat: latitude,
          geofenceLon: longitude,
          geofenceRadius: radius,
        ),
      ),
    );
  }

  void _loadAttendanceHistory() {
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    studentProvider.loadAttendanceHistory();
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = Provider.of<StudentProvider>(context);
    final attendancePercentages = studentProvider.getAttendancePercentages();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          // Attendance Summary Cards
          if (attendancePercentages.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No attendance records yet',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: attendancePercentages.length,
              itemBuilder: (context, index) {
                final entry = attendancePercentages.entries.elementAt(index);
                final subject = entry.key;
                final percentage = entry.value;
                final color = percentage >= 75
                    ? AppTheme.success
                    : percentage >= 50
                        ? AppTheme.warning
                        : AppTheme.error;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          subject,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        CircularProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: color.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                          strokeWidth: 8,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: 24),
          const Text(
            'Recent Attendance',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          // Recent attendance list
          if (studentProvider.attendanceHistory.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No attendance history',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: studentProvider.attendanceHistory.length,
              itemBuilder: (context, index) {
                final entry = studentProvider.attendanceHistory.entries.elementAt(index);
                final subject = entry.key;
                final sessions = entry.value.take(5).toList();

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text(
                      subject,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${sessions.length} sessions'),
                    children: sessions.map((session) {
                      final record = session.records[studentProvider.student?.id];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: record?.isPresent ?? false
                              ? AppTheme.success
                              : AppTheme.error,
                          child: Icon(
                            record?.isPresent ?? false ? Icons.check : Icons.close,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          '${session.date.day}/${session.date.month}/${session.date.year}',
                        ),
                        subtitle: Text('Period: ${session.period}'),
                        trailing: record?.biometricVerified ?? false
                            ? const Icon(
                                Icons.fingerprint,
                                color: AppTheme.success,
                              )
                            : null,
                      );
                    }).toList(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

