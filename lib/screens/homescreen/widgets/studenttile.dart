import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/viewstudentscreen/viewstudentscreen.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';

class Studenttile extends StatelessWidget {
  final StudentModel student;
  final bool gridView;
  const Studenttile({super.key, required this.student, this.gridView = true});

  ImageProvider? _getImageProvider(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http') || path.startsWith('https')) {
      return NetworkImage(path);
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Viewstudentscreen(student: student),
          ),
        );
      },
      child: gridView
          ? Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    CircleAvatar(
                      backgroundImage: _getImageProvider(student.image),
                      child: student.image.isEmpty
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                    Text(student.name),
                    Text(student.email),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () => _onEdit(context),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => _onDelete(context),
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Colors.orange),
              ),
              title: Text(student.name),
              subtitle: Text(student.email),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _onEdit(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _onDelete(context),
                  ),
                ],
              ),
              leading: CircleAvatar(
                backgroundImage: _getImageProvider(student.image),
                child: student.image.isEmpty
                    ? const Icon(Icons.person, color: Colors.white)
                    : null,
              ),
            ),
    );
  }

  void _onEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        // student already carries username — AddOrEditStudent preserves it in edit mode
        builder: (context) => AddOrEditStudent(student: student),
      ),
    );
  }

  void _onDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete "${student.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Pass student.username so the BLoC re-fetches scoped to this admin
              context.read<StudentBloc>().add(
                    DeleteStudent(student.id, student.username ?? ''),
                  );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
