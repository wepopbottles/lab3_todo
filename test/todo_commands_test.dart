import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_todo/models/todo.dart';
import 'package:lab3_todo/models/todo_commands.dart';

import 'todo_command_mock.dart';

void main() {
  late TodoRepositoryMock repository;
  late TodoCommands commands;
  final task = Todo(id: 1, title: 'Задача');

  setUp(() {
    repository = TodoRepositoryMock();
    commands = TodoCommands(repository);
  });

  for (final editing in [false, true]) {
    test('cancelled form with editing=$editing makes zero writes', () {
      expect(commands.saveFormResult(null, editing: editing), isFalse);
      expect(repository.calls, isEmpty);
    });

    test('saved form with editing=$editing writes exactly once', () {
      expect(commands.saveFormResult(task, editing: editing), isTrue);
      expect(repository.calls, [
        (editing ? 'update' : 'add', task, null, null),
      ]);
    });
  }

  test('delete calls the repository once with the selected ID', () {
    commands.delete(task.id);

    expect(repository.calls, [('delete', task.id, null, null)]);
  });

  for (final isFavorite in [false, true]) {
    test('favorite action inverts $isFavorite in one write', () {
      final existing = Todo(id: 2, title: 'Избранное', isFavorite: isFavorite);

      commands.toggleFavorite(existing);

      expect(repository.calls, [('status', existing.id, null, !isFavorite)]);
    });
  }

  test('completion updates only the completion flag in one write', () {
    commands.setCompleted(task.id, true);

    expect(repository.calls, [('status', task.id, true, null)]);
  });
}
