import 'dart:collection';

import '../models/todo.dart';

class TodoRepository {
  final List<Todo> _todos = [];

  List<Todo> get todos => UnmodifiableListView(_todos);

  void add(Todo todo) {
    _todos.add(todo);
  }

  void update(Todo newTodo) {
    final index = _todos.indexWhere((t) => t.id == newTodo.id);
    if (index != -1) {
      _todos[index] = newTodo;
    }
  }

  void updateStatus(int id, {bool? isCompleted, bool? isFavorite}) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index == -1) return;

    final todo = _todos[index];
    _todos[index] = Todo(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      createdAt: todo.createdAt,
      dueDate: todo.dueDate,
      isCompleted: isCompleted ?? todo.isCompleted,
      isFavorite: isFavorite ?? todo.isFavorite,
    );
  }

  void delete(int id) {
    _todos.removeWhere((t) => t.id == id);
  }
}
