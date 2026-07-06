import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/model/todoModel.dart';
import 'package:studentapp/services/todo/todoservices.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final _service = TodoService();

  TodoBloc() : super(TodoInitial()) {
    // ── Fetch: scoped to the logged-in admin's username ──────────────────────
    on<FetchTodo>((event, emit) async {
      emit(TodoLoading());
      try {
        // getAllTodo filters client-side by username — mirrors SQL WHERE username = ?
        final todos = await _service.getAllTodo(event.username);
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoError(error: e.toString()));
      }
    });

    // ── Add: stamp username so the todo is owned by this admin ───────────────
    on<AddTodo>((event, emit) async {
      emit(TodoLoading());
      try {
        await _service.uploadTodo(
          title: event.title,
          completed: false,
          username: event.username, // ownership stamp
        );
        // Re-fetch scoped to this admin
        final todos = await _service.getAllTodo(event.username);
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoError(error: e.toString()));
      }
    });

    // ── Update (checkbox toggle): preserve username in the PUT body ──────────
    on<UpdateTodo>((event, emit) async {
      emit(TodoLoading());
      try {
        await _service.editTodo(
          id: event.id,
          title: event.title,
          completed: event.completed,
          username: event.username,
        );
        final todos = await _service.getAllTodo(event.username);
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoError(error: e.toString()));
      }
    });

    // ── Edit (full update): preserve username in the PUT body ────────────────
    on<EditTodo>((event, emit) async {
      emit(TodoLoading());
      try {
        await _service.editTodo(
          id: event.id,
          title: event.title,
          completed: event.completed,
          username: event.username,
        );
        final todos = await _service.getAllTodo(event.username);
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoError(error: e.toString()));
      }
    });

    // ── Delete: re-fetch scoped list after removal ───────────────────────────
    on<DeleteTodo>((event, emit) async {
      emit(TodoLoading());
      try {
        await _service.deleteTodo(event.id);
        final todos = await _service.getAllTodo(event.username);
        emit(TodoLoaded(todos: todos));
      } catch (e) {
        emit(TodoError(error: e.toString()));
      }
    });
  }
}
