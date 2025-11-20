import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../models/timetable_model.dart';
import '../../services/firebase_service.dart';
import '../../utils/constants.dart';
import 'timetable_upload_screen.dart';

class TimetableManagementScreen extends StatefulWidget {
  const TimetableManagementScreen({super.key});

  @override
  State<TimetableManagementScreen> createState() => _TimetableManagementScreenState();
}

class _TimetableManagementScreenState extends State<TimetableManagementScreen> {
  String? _selectedBranch;
  String? _selectedYear;
  String? _selectedSection;

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final institution = adminProvider.institution;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TimetableUploadScreen(),
                ),
              );
            },
          ),
        ],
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
              const SizedBox(height: 16),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseService.timetable
                    .where('institutionId', isEqualTo: institution?.id)
                    .where('branch', isEqualTo: _selectedBranch)
                    .where('year', isEqualTo: _selectedYear)
                    .where('section', isEqualTo: _selectedSection)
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
                            'No timetable found. Create one to get started.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    );
                  }

                  final timetableDoc = snapshot.data!.docs.first;
                  final timetable = TimetableModel.fromMap({
                    'id': timetableDoc.id,
                    ...timetableDoc.data() as Map<String, dynamic>,
                  });

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Current Timetable',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Last updated: ${timetable.lastUpdated.day}/${timetable.lastUpdated.month}/${timetable.lastUpdated.year}',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...AppConstants.daysOfWeek.map((day) {
                            final periods = timetable.schedule[day] ?? [];
                            return ExpansionTile(
                              title: Text(day),
                              subtitle: Text('${periods.length} periods'),
                              children: periods.asMap().entries.map((entry) {
                                final index = entry.key;
                                final period = entry.value;
                                return ListTile(
                                  leading: CircleAvatar(
                                    child: Text('${index + 1}'),
                                  ),
                                  title: Text(period.subject),
                                  subtitle: Text(
                                    '${period.startTime} - ${period.endTime}\n${period.teacherName}',
                                  ),
                                );
                              }).toList(),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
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
