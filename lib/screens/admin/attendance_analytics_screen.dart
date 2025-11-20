import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../services/firebase_service.dart';
import '../../models/attendance_model.dart';

class AttendanceAnalyticsScreen extends StatefulWidget {
  const AttendanceAnalyticsScreen({super.key});

  @override
  State<AttendanceAnalyticsScreen> createState() => _AttendanceAnalyticsScreenState();
}

class _AttendanceAnalyticsScreenState extends State<AttendanceAnalyticsScreen> {
  String? _selectedBranch;
  String? _selectedYear;
  String? _selectedSection;

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final institution = adminProvider.institution;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedBranch,
                      decoration: const InputDecoration(
                        labelText: 'Branch',
                        prefixIcon: Icon(Icons.business),
                      ),
                      items: institution?.branches.map((branch) {
                        return DropdownMenuItem(
                          value: branch,
                          child: Text(branch),
                        );
                      }).toList() ?? [],
                      onChanged: (value) {
                        setState(() => _selectedBranch = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedYear,
                            decoration: const InputDecoration(
                              labelText: 'Year',
                              prefixIcon: Icon(Icons.calendar_today),
                            ),
                            items: ['1', '2', '3', '4'].map((year) {
                              return DropdownMenuItem(
                                value: year,
                                child: Text('Year $year'),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedYear = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedSection,
                            decoration: const InputDecoration(
                              labelText: 'Section',
                              prefixIcon: Icon(Icons.group),
                            ),
                            items: ['A', 'B', 'C', 'D'].map((section) {
                              return DropdownMenuItem(
                                value: section,
                                child: Text('Section $section'),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedSection = value);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_selectedBranch != null &&
                _selectedYear != null &&
                _selectedSection != null) ...[
              const SizedBox(height: 24),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseService.attendance
                    .where('classId',
                        isEqualTo:
                            '$_selectedBranch-$_selectedYear-$_selectedSection')
                    .orderBy('date', descending: true)
                    .limit(30)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.data!.docs.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No attendance records found',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    );
                  }

                  final sessions = snapshot.data!.docs
                      .map((doc) => AttendanceSession.fromMap({
                            'id': doc.id,
                            ...doc.data() as Map<String, dynamic>,
                          }))
                      .toList();

                  // Calculate overall statistics
                  int totalSessions = sessions.length;
                  double avgAttendance = sessions.isEmpty
                      ? 0
                      : sessions
                              .map((s) => s.attendancePercentage)
                              .reduce((a, b) => a + b) /
                          sessions.length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        color: AppTheme.buttonPrimary.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    totalSessions.toString(),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Total Sessions',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${avgAttendance.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.success,
                                    ),
                                  ),
                                  const Text(
                                    'Avg Attendance',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Recent Sessions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...sessions.take(10).map((session) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: session.attendancePercentage >= 75
                                  ? AppTheme.success
                                  : session.attendancePercentage >= 50
                                      ? AppTheme.warning
                                      : AppTheme.error,
                              child: Text(
                                '${session.attendancePercentage.toInt()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(session.subject),
                            subtitle: Text(
                              '${session.date.day}/${session.date.month}/${session.date.year} - Period ${session.period}',
                            ),
                            trailing: Text(
                              '${session.presentCount}/${session.totalCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
