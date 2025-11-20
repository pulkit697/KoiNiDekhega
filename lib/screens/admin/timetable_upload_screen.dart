import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../models/timetable_model.dart';
import '../../services/firebase_service.dart';
import '../../utils/constants.dart';

class TimetableUploadScreen extends StatefulWidget {
  const TimetableUploadScreen({super.key});

  @override
  State<TimetableUploadScreen> createState() => _TimetableUploadScreenState();
}

class _TimetableUploadScreenState extends State<TimetableUploadScreen> {
  final Map<String, List<Period>> _schedule = {};
  String? _selectedBranch;
  String? _selectedYear;
  String? _selectedSection;
  String? _selectedDay = 'Monday';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize schedule for all days
    for (var day in AppConstants.daysOfWeek) {
      _schedule[day] = [];
    }
  }

  void _addPeriod(String day) {
    showDialog(
      context: context,
      builder: (context) => _PeriodDialog(
        onSave: (period) {
          setState(() {
            _schedule[day]!.add(period);
          });
        },
      ),
    );
  }

  void _removePeriod(String day, int index) {
    setState(() {
      _schedule[day]!.removeAt(index);
    });
  }

  Future<void> _saveTimetable() async {
    if (_selectedBranch == null ||
        _selectedYear == null ||
        _selectedSection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select branch, year, and section'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      final institution = adminProvider.institution;

      if (institution == null) {
        throw Exception('Institution not found');
      }

      final timetable = TimetableModel(
        id: const Uuid().v4(),
        institutionId: institution.id,
        branch: _selectedBranch!,
        year: _selectedYear!,
        section: _selectedSection!,
        schedule: _schedule,
        lastUpdated: DateTime.now(),
      );

      await FirebaseService.timetable.doc(timetable.id).set(timetable.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Timetable created successfully'),
            backgroundColor: AppTheme.success,
          ),
        );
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
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final institution = adminProvider.institution;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Timetable'),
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
            const SizedBox(height: 24),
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedDay!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Add Period'),
                          onPressed: () => _addPeriod(_selectedDay!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_schedule[_selectedDay]!.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No periods added yet',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _schedule[_selectedDay]!.length,
                        itemBuilder: (context, index) {
                          final period = _schedule[_selectedDay]![index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${index + 1}'),
                              ),
                              title: Text(period.subject),
                              subtitle: Text(
                                '${period.startTime} - ${period.endTime}\n${period.teacherName}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _removePeriod(_selectedDay!, index),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveTimetable,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Save Timetable',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodDialog extends StatefulWidget {
  final Function(Period) onSave;

  const _PeriodDialog({required this.onSave});

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  final _subjectController = TextEditingController();
  final _teacherIdController = TextEditingController();
  final _teacherNameController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  final _roomController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _teacherIdController.dispose();
    _teacherNameController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _save() {
    if (_subjectController.text.isEmpty ||
        _teacherNameController.text.isEmpty ||
        _startTimeController.text.isEmpty ||
        _endTimeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill required fields'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final period = Period(
      subject: _subjectController.text.trim(),
      teacherId: _teacherIdController.text.trim(),
      teacherName: _teacherNameController.text.trim(),
      startTime: _startTimeController.text.trim(),
      endTime: _endTimeController.text.trim(),
      room: _roomController.text.trim().isEmpty
          ? null
          : _roomController.text.trim(),
    );

    widget.onSave(period);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Period'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject *',
                hintText: 'e.g., Mathematics',
              ),
            ),
            TextField(
              controller: _teacherNameController,
              decoration: const InputDecoration(
                labelText: 'Teacher Name *',
              ),
            ),
            TextField(
              controller: _teacherIdController,
              decoration: const InputDecoration(
                labelText: 'Teacher ID',
                hintText: 'Optional',
              ),
            ),
            TextField(
              controller: _startTimeController,
              decoration: const InputDecoration(
                labelText: 'Start Time *',
                hintText: 'e.g., 09:00',
              ),
            ),
            TextField(
              controller: _endTimeController,
              decoration: const InputDecoration(
                labelText: 'End Time *',
                hintText: 'e.g., 10:00',
              ),
            ),
            TextField(
              controller: _roomController,
              decoration: const InputDecoration(
                labelText: 'Room',
                hintText: 'Optional',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

