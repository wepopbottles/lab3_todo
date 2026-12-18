import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_todo/models/todo.dart';
import 'package:lab3_todo/repositories/todo_repository.dart';

void main() {
  test('the read-only list reflects repository changes', () {
    final repository = TodoRepository();
    final tasks = repository.todos;
    final draft = Todo(id: 1, title: 'Черновик');
    final edited = Todo(id: 1, title: 'Готовая задача');

    repository.add(draft);
    expect(tasks, [draft]);
    expect(() => tasks.add(edited), throwsUnsupportedError);
    expect(() => tasks[0] = edited, throwsUnsupportedError);
    expect(() => tasks.clear(), throwsUnsupportedError);

    repository.update(edited);
    expect(tasks, [edited]);
    repository.delete(edited.id);
    expect(tasks, isEmpty);
  });
}
