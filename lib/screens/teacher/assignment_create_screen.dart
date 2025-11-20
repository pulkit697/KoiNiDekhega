import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/assignment_model.dart';
import '../../services/firebase_service.dart';
import '../../services/firebase_storage_service.dart';

class AssignmentCreateScreen extends StatefulWidget {
  const AssignmentCreateScreen({super.key});

  @override
  State<AssignmentCreateScreen> createState() => _AssignmentCreateScreenState();
}

class _AssignmentCreateScreenState extends State<AssignmentCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedBranch;
  String? _selectedYear;
  String? _selectedSection;
  String? _selectedSubject;
  DateTime? _dueDate;
  String? _attachmentPath;
  String? _attachmentName;
  bool _isLoading = false;
  bool _isUploading = false;

  final List<String> _subjects = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Computer Science',
    'English',
    'History',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.single.path != null) {
        setState(() {
          _attachmentPath = result.files.single.path;
          _attachmentName = result.files.single.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<String?> _uploadFile() async {
    if (_attachmentPath == null) return null;

    setState(() => _isUploading = true);
    try {
      final url = await FirebaseStorageService.uploadFile(
        _attachmentPath!,
        'assignments/${const Uuid().v4()}',
      );
      return url;
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _createAssignment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBranch == null ||
        _selectedYear == null ||
        _selectedSection == null ||
        _selectedSubject == null ||
        _dueDate == null) {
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
      String? attachmentUrl;
      if (_attachmentPath != null) {
        attachmentUrl = await _uploadFile();
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final teacherProvider = Provider.of<TeacherProvider>(context, listen: false);
      
      final sectionId = '$_selectedBranch-$_selectedYear-$_selectedSection';
      final assignment = AssignmentModel(
        id: const Uuid().v4(),
        sectionId: sectionId,
        teacherId: teacherProvider.teacherId!,
        teacherName: authProvider.currentUser?.name ?? 'Teacher',
        subject: _selectedSubject!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        attachmentUrl: attachmentUrl,
        attachmentName: _attachmentName,
        dueDate: _dueDate!,
        createdAt: DateTime.now(),
        submissions: {},
      );

      await teacherProvider.createAssignment(assignment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assignment created successfully'),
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

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        setState(() {
          _dueDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Assignment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Assignment Title',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter assignment title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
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
              InkWell(
                onTap: _selectDueDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Due Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _dueDate != null
                        ? DateFormat('MMM dd, yyyy HH:mm').format(_dueDate!)
                        : 'Select due date',
                    style: TextStyle(
                      color: _dueDate != null
                          ? AppTheme.textPrimary
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_attachmentName != null)
                Card(
                  color: AppTheme.backgroundCard,
                  child: ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(_attachmentName!),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          _attachmentPath = null;
                          _attachmentName = null;
                        });
                      },
                    ),
                  ),
                )
              else
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Attach File'),
                  onPressed: _pickFile,
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_isLoading || _isUploading) ? null : _createAssignment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: (_isLoading || _isUploading)
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Create Assignment',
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
    );
  }
}

