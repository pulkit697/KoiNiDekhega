import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/teacher_provider.dart';
import '../../models/timetable_model.dart';
import '../../utils/constants.dart';
import 'class_cancel_screen.dart';

class ClassScheduleScreen extends StatefulWidget {
  const ClassScheduleScreen({super.key});

  @override
  State<ClassScheduleScreen> createState() => _ClassScheduleScreenState();
}

class _ClassScheduleScreenState extends State<ClassScheduleScreen> {
  String _selectedDay = 'Monday';
  String? _branch;
  String? _year;
  String? _section;

  @override
  Widget build(BuildContext context) {
    final teacherProvider = Provider.of<TeacherProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Class',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _branch,
                    decoration: const InputDecoration(
                      labelText: 'Branch',
                      prefixIcon: Icon(Icons.business),
                    ),
                    items: ['CSE', 'ECE', 'ME', 'CE', 'EE'].map((branch) {
                      return DropdownMenuItem(
                        value: branch,
                        child: Text(branch),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _branch = value);
                      if (value != null) {
                        _loadTimetable();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _year,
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
                            setState(() => _year = value);
                            if (value != null && _branch != null && _section != null) {
                              _loadTimetable();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _section,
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
                            setState(() => _section = value);
                            if (value != null && _branch != null && _year != null) {
                              _loadTimetable();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Day Selector
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.daysOfWeek.length,
              itemBuilder: (context, index) {
                final day = AppConstants.daysOfWeek[index];
                final isSelected = _selectedDay == day;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedDay = day);
                    },
                    selectedColor: AppTheme.buttonPrimary,
                    checkmarkColor: AppTheme.textPrimary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Timetable Display
          if (_branch != null && _year != null && _section != null)
            StreamBuilder<TimetableModel?>(
              stream: teacherProvider.getTimetableStream(_branch!, _year!, _section!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No timetable found for this class',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  );
                }

                final timetable = snapshot.data!;
                final periods = timetable.schedule[_selectedDay] ?? [];

                if (periods.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No classes scheduled for this day',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: periods.length,
                  itemBuilder: (context, index) {
                    final period = periods[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: period.isCancelled
                          ? AppTheme.error.withOpacity(0.1)
                          : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: period.isCancelled
                              ? AppTheme.error
                              : AppTheme.buttonPrimary,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          period.subject,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: period.isCancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${period.startTime} - ${period.endTime}'),
                            if (period.room != null) Text('Room: ${period.room}'),
                            if (period.isCancelled && period.cancellationReason != null)
                              Text(
                                'Cancelled: ${period.cancellationReason}',
                                style: const TextStyle(
                                  color: AppTheme.error,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                        trailing: period.isCancelled
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.cancel_outlined),
                                color: AppTheme.error,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ClassCancelScreen(
                                        timetableId: timetable.id,
                                        day: _selectedDay,
                                        periodIndex: index,
                                        period: period,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  void _loadTimetable() {
    if (_branch != null && _year != null && _section != null) {
      final teacherProvider = Provider.of<TeacherProvider>(context, listen: false);
      teacherProvider.loadTimetable(_branch!, _year!, _section!);
    }
  }
}

