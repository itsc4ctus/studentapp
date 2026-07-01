import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/services/sql/database.dart';

part 'student_event.dart';
part 'student_state.dart';

class StudentBloc extends Bloc<StudentEvent, StudentState> {
  StudentBloc() : super(StudentInitial()) {

    // ─── FETCH ───────────────────────────────────────────────
    // event.username tells us which admin is logged in.
    // We only fetch rows WHERE username = event.username.
    on<FetchStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        final fetchedStudents = await getAllStudents(event.username);
        emit(StudentLoaded(students: fetchedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── ADD ─────────────────────────────────────────────────
    // student.username is already stamped before the event is dispatched.
    // After inserting, re-fetch using that same username to update the list.
    on<AddStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        await addStudent(event.student);
        // Re-fetch scoped to the same admin who added the student
        final updatedStudents = await getAllStudents(event.student.username!);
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
        await editStudent(event.student);
        // Re-fetch scoped to the same admin
        final updatedStudents = await getAllStudents(event.student.username!);
        emit(StudentLoaded(students: updatedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── DELETE ──────────────────────────────────────────────
    // event.username is passed alongside the id so we can re-fetch correctly.
    on<DeleteStudent>((event, emit) async {
      emit(StudentLoading());
      await Future.delayed(const Duration(seconds: 1));
      try {
        await deleteStudent(event.id);
        // Re-fetch scoped to the admin who triggered the delete
        final updatedStudents = await getAllStudents(event.username);
        emit(StudentLoaded(students: updatedStudents));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // ─── SEARCH ──────────────────────────────────────────────
    on<SearchStudent>((event, emit) async {
      try {
        final List<StudentModel> results;
        if (event.query.trim().isEmpty) {
          // Empty query → show all students scoped to this admin
          results = await getAllStudents(event.username);
        } else {
          // Non-empty → search names scoped to this admin
          results = await searchStudents(event.query.trim(), event.username);
        }
        emit(StudentLoaded(students: results));
      } catch (e) {
        emit(StudentError(errorMessage: e.toString()));
      }
    });

    // NOTE: We no longer auto-fetch here because we don't know the username yet.
    // HomeScreen triggers FetchStudent(username) after reading the logged-in user.
  }
}