import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_todo/models/todo.dart';
import 'package:lab3_todo/screens/todo_screen.dart';

import 'todo_command_mock.dart';

void main() {
  late TodoRepositoryMock repository;
  late Todo task;

  setUp(() {
    repository = TodoRepositoryMock();
    task = Todo(id: 1, title: 'Задача');
  });

  Future<void> start(WidgetTester tester, {Todo? existing}) async {
    if (existing != null) repository.seed(existing);
    await tester.pumpWidget(
      MaterialApp(home: TodoScreen(repository: repository)),
    );
  }

  Future<void> closeForm(
    WidgetTester tester,
    Finder opener,
    Todo? result,
  ) async {
    await tester.tap(opener);
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop(result);
    await tester.pumpAndSettle();
  }

  testWidgets('cancelling creation makes zero writes', (tester) async {
    await start(tester);
    await closeForm(tester, find.byType(FloatingActionButton), null);
    expect(repository.calls, isEmpty);
  });

  testWidgets('cancelling editing makes zero writes', (tester) async {
    await start(tester, existing: task);
    await closeForm(tester, find.text(task.title), null);
    expect(repository.calls, isEmpty);
  });

  testWidgets('saving a new task calls add once', (tester) async {
    await start(tester);
    await closeForm(tester, find.byType(FloatingActionButton), task);
    expect(repository.calls, [('add', task, null, null)]);
  });

  testWidgets('saving an edited task calls update once', (tester) async {
    await start(tester, existing: task);
    final edited = Todo(id: task.id, title: 'Новый заголовок');
    await closeForm(tester, find.text(task.title), edited);
    expect(repository.calls, [('update', edited, null, null)]);
  });

  testWidgets('delete calls delete once with the selected ID', (tester) async {
    await start(tester, existing: task);
    await tester.tap(find.byIcon(Icons.delete));
    expect(repository.calls, [('delete', task.id, null, null)]);
  });

  for (final isFavorite in [false, true]) {
    testWidgets('favorite action inverts $isFavorite in one write', (
      tester,
    ) async {
      final existing = Todo(id: 2, title: 'Избранное', isFavorite: isFavorite);
      await start(tester, existing: existing);
      await tester.tap(
        find.byIcon(isFavorite ? Icons.star : Icons.star_border),
      );
      expect(repository.calls, [('status', existing.id, null, !isFavorite)]);
    });
  }

  testWidgets('checkbox updates completion in one write', (tester) async {
    await start(tester, existing: task);
    await tester.tap(find.byType(Checkbox));
    expect(repository.calls, [('status', task.id, true, null)]);
  });
}
