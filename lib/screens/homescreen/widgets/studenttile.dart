import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:studentapp/data/constants.dart';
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
  final imageProvider = _getImageProvider(student.image);

  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Viewstudentscreen(student: student),
        ),
      );
    },
    child: gridView ? _buildGridCard(context, imageProvider) : _buildListCard(context, imageProvider),
  );
}

Widget _buildGridCard(
  BuildContext context,
  ImageProvider? imageProvider,
) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: Container(

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.orange,
          width: 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.orange.shade50,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? const Icon(
                      Icons.person,
                      size: 34,
                      color: Colors.orange,
                    )
                  : null,
            ),
            const SizedBox(height: 14),
            Text(
              student.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 15,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    student.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => _onEdit(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(42, 42),
                    padding: EdgeInsets.zero,
                    foregroundColor: Colors.orange,
                    side: const BorderSide(
                      color: Colors.orange,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Icon(AppConstants.editIcon),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => _onDelete(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(42, 42),
                    padding: EdgeInsets.zero,
                    foregroundColor: Colors.red,
                    side: const BorderSide(
                      color: Colors.red,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Icon(AppConstants.deleteIcon),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildListCard(
  BuildContext context,
  ImageProvider? imageProvider,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 6,
    ),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.orange,
          width: 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.orange.shade50,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? const Icon(
                      Icons.person,
                      color: Colors.orange,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.email_outlined,
                        size: 15,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          student.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: () => _onEdit(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(42, 42),
                padding: EdgeInsets.zero,
                foregroundColor: Colors.orange,
                side: const BorderSide(
                  color: Colors.orange,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Icon(AppConstants.editIcon),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _onDelete(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(42, 42),
                padding: EdgeInsets.zero,
                foregroundColor: Colors.red,
                side: const BorderSide(
                  color: Colors.red,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Icon(AppConstants.deleteIcon),
            ),
          ],
        ),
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
