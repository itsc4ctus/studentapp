part of 'student_bloc.dart';

@immutable
sealed class StudentEvent {}

// Fetches all students from the database
class FetchStudent extends StudentEvent {}

// Carries a fully-built StudentModel to be inserted into the DB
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
  DeleteStudent(this.id);
}

// Carries the search query; the BLoC will call searchStudents(query)
class SearchStudent extends StudentEvent {
  final String query;
  SearchStudent(this.query);
}