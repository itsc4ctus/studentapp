import 'dart:io';
import 'package:flutter/material.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';

class Viewstudentscreen extends StatelessWidget {
  final StudentModel student;
  const Viewstudentscreen({required this.student, Key? key}) : super(key: key);

  ImageProvider _getImageProvider(String path) {
    if (path.isEmpty) {
      return const AssetImage(''); // Fallback handled by widget tree
    }
    if (path.startsWith('http') || path.startsWith('https')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = student.image.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Student Details'),
        centerTitle: true,
        elevation: 0,
        actions: [IconButton(onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddOrEditStudent(student: student),
            ),
          );
        }, icon:Icon(Icons.edit))],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(10),
          child: Column(
            children: [
              // Profile Header Card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 20,
                ),
                child: Column(
                  children: [
                    // Profile Image
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.orange[100],
                          backgroundImage: hasImage
                              ? _getImageProvider(student.image)
                              : null,
                          child: !hasImage
                              ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.orange,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      student.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            size: 16,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            student.email,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Details Grid/List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    _buildDetailTile(
                      context: context,
                      icon: Icons.school_outlined,
                      label: 'Department',
                      value: student.department,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailTile(
                      context: context,
                      icon: Icons.badge_outlined,
                      label: 'Roll Number',
                      value: student.rollNo.toString(),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailTile(
                      context: context,
                      icon: Icons.grid_view_outlined,
                      label: 'Semester',
                      value: 'Semester ${student.semester}',
                    ),
                    const SizedBox(height: 12),
                    _buildDetailTile(
                      context: context,
                      icon: Icons.grade_outlined,
                      label: 'CGPA',
                      value: student.cgpa.toStringAsFixed(2),
                      trailing: _buildCgpaBadge(student.cgpa),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.orange, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildCgpaBadge(double cgpa) {
    Color badgeColor;
    String badgeText;

    if (cgpa >= 3.5) {
      badgeColor = Colors.green;
      badgeText = 'Excellent';
    } else if (cgpa >= 3.0) {
      badgeColor = Colors.blue;
      badgeText = 'Good';
    } else if (cgpa >= 2.0) {
      badgeColor = Colors.orange;
      badgeText = 'Satisfactory';
    } else {
      badgeColor = Colors.red;
      badgeText = 'Needs Work';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor.withOpacity(0.5)),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          color: badgeColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
