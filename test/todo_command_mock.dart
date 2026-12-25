import 'package:lab3_todo/models/todo.dart';
import 'package:lab3_todo/repositories/todo_repository.dart';

class TodoRepositoryMock extends TodoRepository {
  final calls = <(String, Object, bool?, bool?)>[];

  void seed(Todo todo) => super.add(todo);

  @override
  void add(Todo todo) => calls.add(('add', todo, null, null));

  @override
  void update(Todo todo) => calls.add(('update', todo, null, null));

  @override
  void delete(int id) => calls.add(('delete', id, null, null));

  @override
  void updateStatus(int id, {bool? isCompleted, bool? isFavorite}) =>
      calls.add(('status', id, isCompleted, isFavorite));
}
