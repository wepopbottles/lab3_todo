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

  test('status updates preserve the other status and task details', () {
    final repository = TodoRepository();
    final task = Todo(
      id: 1,
      title: 'Задача',
      description: 'Описание',
      createdAt: DateTime(2026, 1, 1),
      dueDate: DateTime(2026, 1, 2),
    );
    repository.add(task);

    repository.updateStatus(task.id, isFavorite: true);
    repository.updateStatus(task.id, isCompleted: true);
    repository.updateStatus(task.id, isFavorite: false);

    final updated = repository.todos.single;
    expect(updated.id, task.id);
    expect(updated.title, task.title);
    expect(updated.description, task.description);
    expect(updated.createdAt, task.createdAt);
    expect(updated.dueDate, task.dueDate);
    expect(updated.isCompleted, isTrue);
    expect(updated.isFavorite, isFalse);
    expect(task.isCompleted, isFalse);
    expect(task.isFavorite, isFalse);
  });
}
