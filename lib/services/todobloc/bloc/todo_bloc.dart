import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:studentapp/model/todoModel.dart';
import 'package:studentapp/services/todo/todoservices.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc() : super(TodoInitial()) {
    on<AddTodo>((event, emit) async {
      emit(TodoLoading());
      await TodoService().uploadTodo(title: event.title, completed: false);
      final todos = await TodoService().getAllTodo();
      emit(TodoLoaded(todos: todos));
    });
    on<EditTodo>((event, emit) async {
      emit(TodoLoading());
      await TodoService().editTodo(
        id: event.id,
        title: event.title,
        completed: false,
      );
      final todos = await TodoService().getAllTodo();
      emit(TodoLoaded(todos: todos));
    });
    on<DeleteTodo>((event, emit) async {
      emit(TodoLoading());
      await TodoService().deleteTodo(event.id);
      final todos = await TodoService().getAllTodo();
      emit(TodoLoaded(todos: todos));
    });
    on<FetchTodo>((event, emit) async {
      emit(TodoLoading());
      final todos = await TodoService().getAllTodo();
      emit(TodoLoaded(todos: todos));
    });
    on<UpdateTodo>((event, emit) async {
      emit(TodoLoading());
      await TodoService().editTodo(id:event.id,title:  event.title, completed: event.completed);
      final todos = await TodoService().getAllTodo();
      emit(TodoLoaded(todos: todos));
    });
  }
}
