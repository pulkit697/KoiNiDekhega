import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/teacher_provider.dart';
import '../../services/location_service.dart';
import 'attendance_active_screen.dart';

class AttendanceSessionScreen extends StatefulWidget {
  const AttendanceSessionScreen({super.key});

  @override
  State<AttendanceSessionScreen> createState() => _AttendanceSessionScreenState();
}

class _AttendanceSessionScreenState extends State<AttendanceSessionScreen> {
  String? _selectedBranch;
  String? _selectedYear;
  String? _selectedSection;
  String? _selectedSubject;
  String? _selectedPeriod;
  double _geofenceRadius = 100.0;
  bool _isLoading = false;

  final List<String> _subjects = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Computer Science',
    'English',
    'History',
  ];

  Future<void> _startAttendance() async {
    if (_selectedBranch == null ||
        _selectedYear == null ||
        _selectedSection == null ||
        _selectedSubject == null ||
        _selectedPeriod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get current location
      final position = await LocationService.getCurrentLocation();
      if (position == null) {
        throw Exception('Unable to get location. Please enable location services.');
      }

      final teacherProvider = Provider.of<TeacherProvider>(context, listen: false);
      final classId = '$_selectedBranch-$_selectedYear-$_selectedSection';
      
      final sessionId = await teacherProvider.startAttendanceSession(
        classId: classId,
        subject: _selectedSubject!,
        period: _selectedPeriod!,
        latitude: position.latitude,
        longitude: position.longitude,
        radius: _geofenceRadius,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AttendanceActiveScreen(
              sessionId: sessionId,
              classId: classId,
              subject: _selectedSubject!,
            ),
          ),
        );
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Start Attendance Session',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select class details and location to start attendance',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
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
                    items: ['CSE', 'ECE', 'ME', 'CE', 'EE'].map((branch) {
                      return DropdownMenuItem(
                        value: branch,
                        child: Text(branch),
                      );
                    }).toList(),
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
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedSubject,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      prefixIcon: Icon(Icons.book),
                    ),
                    items: _subjects.map((subject) {
                      return DropdownMenuItem(
                        value: subject,
                        child: Text(subject),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedSubject = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedPeriod,
                    decoration: const InputDecoration(
                      labelText: 'Period',
                      prefixIcon: Icon(Icons.schedule),
                    ),
                    items: List.generate(8, (index) {
                      return DropdownMenuItem(
                        value: 'Period ${index + 1}',
                        child: Text('Period ${index + 1}'),
                      );
                    }),
                    onChanged: (value) {
                      setState(() => _selectedPeriod = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Geofence Radius: ${_geofenceRadius.toInt()} meters',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Slider(
                        value: _geofenceRadius,
                        min: 50,
                        max: 200,
                        divisions: 15,
                        label: '${_geofenceRadius.toInt()}m',
                        onChanged: (value) {
                          setState(() => _geofenceRadius = value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _startAttendance,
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
                              'Start Attendance',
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
          ),
        ],
      ),
    );
  }
}

