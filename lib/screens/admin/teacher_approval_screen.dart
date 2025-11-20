import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/admin_provider.dart';

class TeacherApprovalScreen extends StatelessWidget {
  const TeacherApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Approve Teachers'),
      ),
      body: adminProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminProvider.teachers.isEmpty
              ? const Center(
                  child: Text(
                    'No pending teachers',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: adminProvider.teachers.length,
                  itemBuilder: (context, index) {
                    final teacher = adminProvider.teachers[index];
                    return Card(
                      child: ListTile(
                        title: Text(teacher.name),
                        subtitle: Text(teacher.email),
                        trailing: teacher.isApproved
                            ? const Chip(
                                label: Text('Approved'),
                                backgroundColor: AppTheme.success,
                              )
                            : ElevatedButton(
                                onPressed: () async {
                                  try {
                                    await adminProvider.approveTeacher(teacher.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Teacher approved'),
                                          backgroundColor: AppTheme.success,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Error: ${e.toString()}'),
                                          backgroundColor: AppTheme.error,
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text('Approve'),
                              ),
                      ),
                    );
                  },
                ),
    );
  }
}

