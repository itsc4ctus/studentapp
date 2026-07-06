part of 'todo_bloc.dart';

@immutable
sealed class TodoEvent {}

/// Fetch all todos that belong to [username]
class FetchTodo extends TodoEvent {
  final String username;
  FetchTodo({required this.username});
}

/// Add a new todo owned by [username]
class AddTodo extends TodoEvent {
  final String title;
  final bool completed;
  final String username;
  AddTodo({required this.title, required this.completed, required this.username});
}

/// Toggle or edit an existing todo — username kept to preserve ownership
class UpdateTodo extends TodoEvent {
  final String id;
  final String title;
  final bool completed;
  final String username;
  UpdateTodo({required this.id, required this.title, required this.completed, required this.username});
}

/// Full edit of an existing todo — username kept to preserve ownership
class EditTodo extends TodoEvent {
  final String id;
  final String title;
  final bool completed;
  final String username;
  EditTodo({required this.id, required this.title, required this.completed, required this.username});
}

/// Delete a todo by ID — username still needed to re-fetch scoped list after
class DeleteTodo extends TodoEvent {
  final String id;
  final String username;
  DeleteTodo({required this.id, required this.username});
}
