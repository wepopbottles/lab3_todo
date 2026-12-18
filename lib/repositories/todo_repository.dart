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

  void delete(int id) {
    _todos.removeWhere((t) => t.id == id);
  }
}
