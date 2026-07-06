import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:studentapp/data/constants.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/screens/homescreen/homescreen.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';

class AddOrEditStudent extends StatefulWidget {
  final StudentModel? student;
  // The logged-in admin's username — required when adding a new student
  // so the DB row is tagged with the correct owner.
  // When editing, the username is taken from the existing student instead.
  final String? username;
  const AddOrEditStudent({super.key, this.student, this.username});

  @override
  State<AddOrEditStudent> createState() => _AddOrEditStudentState();
}

class _AddOrEditStudentState extends State<AddOrEditStudent> {
  // GlobalKey ties the Form widget to this state so we can call _formKey.currentState!.validate()
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _departmentController = TextEditingController();
  final _semesterController = TextEditingController();
  final _cgpaController = TextEditingController();
  String _imagePath = '';
  // Tracks whether the user tried to submit without an image, to show the red border
  bool _imageError = false;
  final ImagePicker _picker = ImagePicker();

  // True when a student was passed in — this is edit mode, not add mode
  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    // If a student was passed, pre-fill all fields with their existing data
    if (_isEditing) {
      final s = widget.student!;
      _nameController.text = s.name;
      _emailController.text = s.email;
      _rollNoController.text = s.rollNo.toString();
      _departmentController.text = s.department;
      _semesterController.text = s.semester.toString();
      _cgpaController.text = s.cgpa.toString();
      _imagePath = s.image; // pre-fill image path so existing image is shown
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _rollNoController.dispose();
    _departmentController.dispose();
    _semesterController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _imagePath = pickedFile.path;
          _imageError = false; // clear error once image is picked
        });
      }
    } on PlatformException catch (e) {
      debugPrint('Error picking image: $e');
      String errorMessage = 'Failed to pick image.';
      if (e.code == 'photo_access_denied' || e.code == 'camera_access_denied') {
        errorMessage =
            'Permission denied. Please grant library/camera permission in settings.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      debugPrint('General error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred while picking image.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              const ListTile(
                title: Text(
                  'Select Image Source',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.orange),
                title: const Text('Photo Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.orange),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Validates the form & image, then shows a confirmation dialog.
  void _validateAndConfirm() {
    // Validate image manually — it is outside the Form widget
    if (_imagePath.isEmpty) {
      setState(() => _imageError = true);
    }

    // Validate all TextFormFields. Returns false if any validator returns an error string.
    final isFormValid = _formKey.currentState!.validate();

    // Stop early if form or image is invalid
    if (!isFormValid || _imagePath.isEmpty) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final rollNo = int.tryParse(_rollNoController.text.trim()) ?? 0;
    final department = _departmentController.text.trim();
    final semester = int.tryParse(_semesterController.text.trim()) ?? 0;
    final cgpa = double.tryParse(_cgpaController.text.trim()) ?? 0.0;

    // Reuse the existing id when editing, generate a new one when adding
    final student = StudentModel(
      id: _isEditing
          ? widget.student!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      rollNo: rollNo,
      department: department,
      semester: semester,
      cgpa: cgpa,
      image: _imagePath,
      // When editing: keep the existing username (it belongs to the original admin).
      // When adding:  stamp the logged-in admin's username from the widget param.
      username: _isEditing ? widget.student!.username : widget.username,
    );

    _showConfirmationDialog(student);
  }

  /// Shows a dialog summarising student details and asks the user to confirm.
  void _showConfirmationDialog(StudentModel student) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(
                _isEditing ? Icons.edit_note : Icons.person_add,
                color: Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                _isEditing ? 'Confirm Update' : 'Confirm Student',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Please review the details before saving:',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const Divider(height: 20),
                _confirmRow(Icons.person, 'Name', student.name),
                _confirmRow(Icons.email, 'Email', student.email),
                _confirmRow(
                    Icons.numbers, 'Roll No', student.rollNo.toString()),
                _confirmRow(
                    Icons.school, 'Department', student.department),
                _confirmRow(Icons.layers, 'Semester',
                    student.semester.toString()),
                _confirmRow(
                    Icons.star, 'CGPA', student.cgpa.toStringAsFixed(2)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
                _saveStudent(student);
              },
              child: Text(_isEditing ? 'Update' : 'Confirm'),
            ),
          ],
        );
      },
    );
  }

  /// Builds a single detail row inside the confirmation dialog.
  Widget _confirmRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 14),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Dispatches the BLoC event and navigates to the HomeScreen, clearing the route stack.
  void _saveStudent(StudentModel student) {
    if (_isEditing) {
      // Dispatch EditStudent event — BLoC calls editStudent(student) in the DB
      context.read<StudentBloc>().add(EditStudent(student));
    } else {
      // Dispatch AddStudent event — BLoC calls addStudent(student) in the DB
      context.read<StudentBloc>().add(AddStudent(student));
    }

    // Show a success snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Student updated successfully'
              : 'Student added successfully',
        ),
        backgroundColor: Colors.green,
      ),
    );

    // Instead of popping back (which could land back in AddOrEditStudent or ViewStudentScreen),
    // we clear the navigation stack and go to the HomeScreen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPickedImage = _imagePath.isNotEmpty;
    return Scaffold(
      // AppBar title changes dynamically based on whether we are adding or editing
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFFF6F00),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isEditing ? AppConstants.editIcon : AppConstants.addIcon,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 10),
            Text(
              _isEditing ? 'Edit Student' : 'Add Student',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            // Form widget groups all TextFormFields together.
            // Validation is triggered by _formKey.currentState!.validate()
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  // Image picker — not a form field, validated manually in _submitData
                  GestureDetector(
                    onTap: () => _showImageSourceActionSheet(context),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          // Show red border when user tried to submit without image
                          backgroundColor: _imageError
                              ? Colors.red
                              : Colors.orange[100],
                          backgroundImage: hasPickedImage
                              ? FileImage(File(_imagePath))
                              : null,
                          child: !hasPickedImage
                              ? Icon(
                                  Icons.camera_alt,
                                  size: 40,
                                  color: _imageError
                                      ? Colors.white
                                      : Colors.orange,
                                )
                              : null,
                        ),
                        // Show error text below avatar when image is missing
                        if (_imageError)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              'Please select a student image',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // TextFormField has a `validator` callback.
                  // It receives the current field value and returns an error string
                  // (shown below the field in red) or null if valid.
                  TextFormField(
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Name',
                      hintText: 'Enter your name',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null; // null means valid
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Email',
                      hintText: 'Enter your email',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!value.trim().contains('@')) {
                        return 'Enter a valid email (must contain @)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _rollNoController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Roll No',
                      hintText: 'Enter roll no (1 – 1000)',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Roll No is required';
                      }
                      final n = int.tryParse(value.trim());
                      if (n == null || n < 1 || n > 1000) {
                        return 'Roll No must be between 1 and 1000';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _departmentController,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.words,
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Department',
                      hintText: 'Enter your department',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Department is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _semesterController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'Semester',
                      hintText: 'Enter semester (1 – 8)',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Semester is required';
                      }
                      final n = int.tryParse(value.trim());
                      if (n == null || n < 1 || n > 8) {
                        return 'Semester must be between 1 and 8';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _cgpaController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*')),
                    ],
                    contextMenuBuilder: (context, editableTextState) =>
                        const SizedBox.shrink(),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: 'CGPA',
                      hintText: 'Enter CGPA (0.0 – 10.0)',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'CGPA is required';
                      }
                      final d = double.tryParse(value.trim());
                      if (d == null || d < 0.0 || d > 10.0) {
                        return 'CGPA must be between 0.0 and 10.0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _validateAndConfirm,
                    // Button label also changes based on add/edit mode
                    child: Text(_isEditing ? 'Update Student' : 'Add Student'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
