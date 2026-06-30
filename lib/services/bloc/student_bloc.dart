import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/services/sql/database.dart';

part 'student_event.dart';
part 'student_state.dart';

class StudentBloc extends Bloc<StudentEvent, StudentState> {
  StudentBloc() : super(StudentInitial()) {

    // ─── FETCH ───────────────────────────────────────────────
    on<FetchStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        final fetchedStudents = await getAllStudents();
        emit(StudentLoaded(students: fetchedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── ADD ─────────────────────────────────────────────────
    on<AddStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        // Insert the new student into the DB
        await addStudent(event.student);
        // Re-fetch the full list so the UI stays in sync
        final updatedStudents = await getAllStudents();
        emit(StudentLoaded(students: updatedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── EDIT ────────────────────────────────────────────────
    on<EditStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        // Update the matching row in the DB (matched by student.id)
        await editStudent(event.student);
        // Re-fetch so the list reflects the change
        final updatedStudents = await getAllStudents();
        emit(StudentLoaded(students: updatedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── DELETE ──────────────────────────────────────────────
    on<DeleteStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        // Remove the row whose id matches event.id
        await deleteStudent(event.id);
        // Re-fetch so the deleted student disappears from the list
        final updatedStudents = await getAllStudents();
        emit(StudentLoaded(students: updatedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── SEARCH ──────────────────────────────────────────────
    on<SearchStudent>((event, emit) async {
      // No loading spinner for search — keeps typing feel instant
      try {
        final List<StudentModel> results;
        if (event.query.trim().isEmpty) {
          // Empty query → show all students (same as FetchStudent)
          results = await getAllStudents();
        } else {
          // Non-empty → ask DB for matching names via LIKE '%query%'
          results = await searchStudents(event.query.trim());
        }
        emit(StudentLoaded(students: results));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // Auto-fetch students as soon as all handlers are registered
    add(FetchStudent());
  }
}