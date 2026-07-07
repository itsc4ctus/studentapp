import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';
import 'package:studentapp/data/constants.dart';
import 'package:studentapp/model/todoModel.dart';
import 'package:studentapp/services/sql/userdatabase.dart';
import 'package:studentapp/services/todobloc/bloc/todo_bloc.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final _titleController = TextEditingController();
  // The username of the currently logged-in admin — loaded once in initState.
  // Every event dispatched to TodoBloc carries this so todos stay scoped.
  String _username = '';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _showAddTodoSheet(BuildContext context) {
    _titleController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // so the sheet rises above the keyboard
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Todo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Buy groceries',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.orange, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final title = _titleController.text.trim();
                  if (title.isEmpty) return;
                  // Dispatch AddTodo — username stamps ownership on the new todo
                  context.read<TodoBloc>().add(
                        AddTodo(
                          title: title,
                          completed: false,
                          username: _username,
                        ),
                      );
                  Navigator.of(sheetContext).pop();
                },
                icon: const Icon(Icons.check),
                label: const Text('Add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUsernameAndFetch();
  }

  /// Reads the logged-in admin's username from the local DB,
  /// then fetches only their todos — mirrors HomeScreen._loadUsernameAndFetch.
  Future<void> _loadUsernameAndFetch() async {
    final user = await UserDatabase.instance.getLoggedInUser();
    if (!mounted) return;
    _username = user?.username ?? '';
    context.read<TodoBloc>().add(FetchTodo(username: _username));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFFF6F00),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              AppConstants.todoIcon,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 10),
            const Text(
              'Todo List',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Remix.refresh_line),
            tooltip: 'Refresh Todos',
            onPressed: () {
              context.read<TodoBloc>().add(FetchTodo(username: _username));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            BlocBuilder<TodoBloc, TodoState>(
              builder: (context, state) {
                if (state is TodoLoading || state is TodoInitial) {
                  return const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (state is TodoLoaded) {
                  if (state.todos.isEmpty) {
                    return const Expanded(
                      child: Center(
                        child: Text(
                          'No todos yet. Tap + to add one!',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }
                  return Expanded(
                    child: ListView.builder(
                      itemCount: state.todos.length,
                      itemBuilder: (context, index) {
                        final todo = state.todos[index];
                        return TodoTile(todo: todo);
                      },
                    ),
                  );
                } else if (state is TodoError) {
                  return Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            state.error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.read<TodoBloc>().add(FetchTodo(username: _username)),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // heroTag: null prevents the "multiple heroes with same tag" crash
        // when this screen shares a Navigator with other screens that also
        // have FloatingActionButtons.
        heroTag: null,
        onPressed: () => _showAddTodoSheet(context),
        backgroundColor: Colors.orange,
        child: Icon(AppConstants.addIcon, color: Colors.white),
      ),
    );
  }
}



class TodoTile extends StatelessWidget {
  final Todomodel todo;
  const TodoTile({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.orange, width: 1.3),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // ── Status icon circle ──────────────────────────────────
              CircleAvatar(
                radius: 22,
                backgroundColor: todo.completed
                    ? Colors.orange.shade50
                    : Colors.grey.shade100,
                child: Icon(
                  todo.completed
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  color: todo.completed ? Colors.orange : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),

              // ── Title ───────────────────────────────────────────────
              Expanded(
                child: Text(
                  todo.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    decoration: todo.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: todo.completed ? Colors.grey : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // ── Checkbox ────────────────────────────────────────────
              // Dispatches UpdateTodo to toggle the completed state
              Checkbox(
                value: todo.completed,
                activeColor: Colors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (checked) {
                  context.read<TodoBloc>().add(
                    UpdateTodo(
                      id: todo.id,
                      title: todo.title,
                      completed: checked ?? false,
                      username: todo.username, // preserve owner
                    ),
                  );
                },
              ),

              // ── Delete button ───────────────────────────────────────
              OutlinedButton(
                onPressed: () => _onDelete(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(42, 42),
                  padding: EdgeInsets.zero,
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Icon(AppConstants.deleteIcon),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Todo'),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<TodoBloc>().add(
                DeleteTodo(id: todo.id, username: todo.username),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
