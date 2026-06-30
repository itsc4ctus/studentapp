part of 'student_bloc.dart';

@immutable
sealed class StudentState {}

// 1. Initial State (Before anything happens)
class StudentInitial extends StudentState {}

// 2. Loading State (When fetching data from the DB)
class StudentLoading extends StudentState {}

// 3. Loaded State (When data is ready)
class StudentLoaded extends StudentState {
  final List<StudentModel> students;
  StudentLoaded({required this.students});
}

// 4. Error State (Just in case something goes wrong)
class StudentError extends StudentState {
  final String errorMessage;
  StudentError({required this.errorMessage});
}