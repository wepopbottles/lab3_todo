import 'todo.dart';

enum TodoFilter {
  all('Все'),
  active('Активные'),
  completed('Выполненные');

  const TodoFilter(this.label);

  final String label;
}

enum TodoSort {
  date('По дате'),
  title('По названию');

  const TodoSort(this.label);

  final String label;
}

List<Todo> selectTodos(
  Iterable<Todo> todos, {
  required TodoFilter filter,
  required String searchQuery,
  required TodoSort sortBy,
}) {
  var result = switch (filter) {
    TodoFilter.all => todos.toList(),
    TodoFilter.active => todos.where((todo) => !todo.isCompleted).toList(),
    TodoFilter.completed => todos.where((todo) => todo.isCompleted).toList(),
  };

  if (searchQuery.isNotEmpty) {
    final query = searchQuery.toLowerCase();
    result = result
        .where((t) => t.title.toLowerCase().contains(query))
        .toList();
  }

  result.sort((a, b) {
    if (a.isFavorite != b.isFavorite) {
      return a.isFavorite ? -1 : 1;
    }

    return switch (sortBy) {
      TodoSort.title => a.title.compareTo(b.title),
      TodoSort.date => b.createdAt.compareTo(a.createdAt),
    };
  });

  return result;
}
