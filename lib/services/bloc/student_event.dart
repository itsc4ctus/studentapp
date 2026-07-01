part of 'student_bloc.dart';

@immutable
sealed class StudentEvent {}

// Fetches students that belong to [username] only.
// Every admin passes their own username so they see only their students.
class FetchStudent extends StudentEvent {
  final String username;
  FetchStudent(this.username);
}

// Carries a fully-built StudentModel (with username stamped on it) to be inserted into the DB
class AddStudent extends StudentEvent {
  final StudentModel student;
  AddStudent(this.student);
}

// Carries an updated StudentModel; the BLoC will call editStudent(student)
class EditStudent extends StudentEvent {
  final StudentModel student;
  EditStudent(this.student);
}

// Carries just the id string; the BLoC will call deleteStudent(id)
class DeleteStudent extends StudentEvent {
  final String id;
  // username is needed so the re-fetch after delete is also scoped correctly
  final String username;
  DeleteStudent(this.id, this.username);
}

// Carries the search query AND the username to scope results to this admin only
class SearchStudent extends StudentEvent {
  final String query;
  final String username;
  SearchStudent(this.query, this.username);
}