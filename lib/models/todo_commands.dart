import '../repositories/todo_repository.dart';
import 'todo.dart';

class TodoCommands {
  const TodoCommands(this._repository);

  final TodoRepository _repository;

  bool saveFormResult(Todo? result, {required bool editing}) {
    if (result == null) return false;

    if (editing) {
      _repository.update(result);
    } else {
      _repository.add(result);
    }
    return true;
  }

  void delete(int id) => _repository.delete(id);

  void toggleFavorite(Todo todo) =>
      _repository.updateStatus(todo.id, isFavorite: !todo.isFavorite);

  void setCompleted(int id, bool? value) =>
      _repository.updateStatus(id, isCompleted: value);
}
