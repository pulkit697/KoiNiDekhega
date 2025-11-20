import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/student_provider.dart';
import '../../services/location_service.dart';
import '../../services/biometric_service.dart';
import '../../services/firebase_service.dart';

class AttendanceMarkScreen extends StatefulWidget {
  final String sessionId;
  final String classId;
  final double geofenceLat;
  final double geofenceLon;
  final double geofenceRadius;

  const AttendanceMarkScreen({
    super.key,
    required this.sessionId,
    required this.classId,
    required this.geofenceLat,
    required this.geofenceLon,
    required this.geofenceRadius,
  });

  @override
  State<AttendanceMarkScreen> createState() => _AttendanceMarkScreenState();
}

class _AttendanceMarkScreenState extends State<AttendanceMarkScreen> {
  bool _isCheckingLocation = false;
  bool _isVerifyingBiometric = false;
  bool _isMarking = false;
  String? _statusMessage;
  bool _isWithinGeofence = false;

  @override
  void initState() {
    super.initState();
    _checkLocation();
  }

  Future<void> _checkLocation() async {
    setState(() {
      _isCheckingLocation = true;
      _statusMessage = 'Checking your location...';
    });

    try {
      final position = await LocationService.getCurrentLocation();
      if (position == null) {
        throw Exception('Unable to get location. Please enable location services.');
      }

      final isWithin = LocationService.isWithinGeofence(
        position.latitude,
        position.longitude,
        widget.geofenceLat,
        widget.geofenceLon,
        widget.geofenceRadius,
      );

      setState(() {
        _isWithinGeofence = isWithin;
        _isCheckingLocation = false;
        _statusMessage = isWithin
            ? 'Location verified. Please authenticate to mark attendance.'
            : 'You are outside the attendance area. Please move closer to the classroom.';
      });

      if (isWithin) {
        await _verifyBiometric();
      }
    } catch (e) {
      setState(() {
        _isCheckingLocation = false;
        _statusMessage = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> _verifyBiometric() async {
    setState(() {
      _isVerifyingBiometric = true;
      _statusMessage = 'Please authenticate using biometric...';
    });

    try {
      final isAvailable = await BiometricService.isAvailable();
      if (!isAvailable) {
        throw Exception('Biometric authentication not available on this device');
      }

      final authenticated = await BiometricService.authenticate(
        reason: 'Please authenticate to mark your attendance',
      );

      if (authenticated) {
        await _markAttendance();
      } else {
        setState(() {
          _isVerifyingBiometric = false;
          _statusMessage = 'Biometric authentication failed. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _isVerifyingBiometric = false;
        _statusMessage = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> _markAttendance() async {
    setState(() {
      _isMarking = true;
      _statusMessage = 'Marking attendance...';
    });

    try {
      final studentProvider = Provider.of<StudentProvider>(context, listen: false);
      await studentProvider.markAttendance(widget.sessionId, true);

      if (mounted) {
        setState(() {
          _isMarking = false;
          _statusMessage = 'Attendance marked successfully!';
        });

        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      setState(() {
        _isMarking = false;
        _statusMessage = 'Error marking attendance: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = Provider.of<StudentProvider>(context);
    final student = studentProvider.student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isCheckingLocation || _isVerifyingBiometric || _isMarking)
              const CircularProgressIndicator()
            else if (_isWithinGeofence)
              const Icon(
                Icons.check_circle,
                size: 80,
                color: AppTheme.success,
              )
            else
              const Icon(
                Icons.location_off,
                size: 80,
                color: AppTheme.error,
              ),
            const SizedBox(height: 24),
            if (_statusMessage != null)
              Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            const SizedBox(height: 32),
            if (!_isWithinGeofence && !_isCheckingLocation)
              ElevatedButton(
                onPressed: _checkLocation,
                child: const Text('Check Location Again'),
              ),
            if (_isWithinGeofence && !_isVerifyingBiometric && !_isMarking)
              ElevatedButton(
                onPressed: _verifyBiometric,
                child: const Text('Authenticate & Mark Attendance'),
              ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Session Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (student != null) ...[
                      _InfoRow(label: 'Student', value: student.name),
                      _InfoRow(
                        label: 'Class',
                        value: '${student.branch} - Year ${student.year} - Section ${student.section}',
                      ),
                    ],
                    _InfoRow(
                      label: 'Geofence Radius',
                      value: '${widget.geofenceRadius.toInt()} meters',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

