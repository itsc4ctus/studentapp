part of 'todo_bloc.dart';

@immutable
sealed class TodoEvent {}

class AddTodo extends TodoEvent {
  
  final String title;
  final bool completed;
  AddTodo({required this.title, required this.completed});
}

class EditTodo extends TodoEvent {
  final String id;
  final String title;
  final bool completed;
  EditTodo({required this.id, required this.title, required this.completed});
}

class DeleteTodo extends TodoEvent {
  final String id;
  DeleteTodo({required this.id});
}

class FetchTodo extends TodoEvent {
  FetchTodo();
}

class UpdateTodo extends TodoEvent {
  final String id;
  final String title;
  final bool completed;
  UpdateTodo({required this.id, required this.title, required this.completed});
}
