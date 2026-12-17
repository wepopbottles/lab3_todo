import '../models/todo.dart';

class TodoRepository {
  final List<Todo> todos = [];

  void add(Todo todo) {
    todos.add(todo);
  }

  void update(Todo newTodo) {
    final index = todos.indexWhere((t) => t.id == newTodo.id);
    if (index != -1) {
      todos[index] = newTodo;
    }
  }

  void delete(int id) {
    todos.removeWhere((t) => t.id == id);
  }
}