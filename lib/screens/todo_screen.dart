import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../repositories/todo_repository.dart';
import 'todo_form_screen.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final repository = TodoRepository();

  String filter = 'Все';
  String searchQuery = '';
  String sortBy = 'Дата';

  // список задач с учётом фильтра, поиска и сортировки
  List<Todo> getVisibleTodos() {
    var result = repository.todos.toList();

    if (filter == 'Активные') {
      result = result.where((t) => !t.isCompleted).toList();
    } else if (filter == 'Выполненные') {
      result = result.where((t) => t.isCompleted).toList();
    }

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

      if (sortBy == 'Название') {
        return a.title.compareTo(b.title);
      }

      return b.createdAt.compareTo(a.createdAt);
    });

    return result;
  }

  Future<void> openForm([Todo? todo]) async {
    final result = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (context) => TodoFormScreen(todo: todo)),
    );

    if (result == null) return;

    setState(() {
      if (todo == null) {
        repository.add(result);
      } else {
        repository.update(result);
      }
    });
  }

  void deleteTodo(int id) {
    setState(() {
      repository.delete(id);
    });
  }

  void toggleFavorite(Todo todo) {
    setState(() {
      todo.isFavorite = !todo.isFavorite;
      repository.update(todo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final todos = getVisibleTodos();

    return Scaffold(
      appBar: AppBar(title: const Text('Мои задачи'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Поиск задач...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                filterButton('Все'),
                filterButton('Активные'),
                filterButton('Выполненные'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Сортировка:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: sortBy,
                  items: const [
                    DropdownMenuItem(value: 'Дата', child: Text('По дате')),
                    DropdownMenuItem(
                      value: 'Название',
                      child: Text('По названию'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      sortBy = value;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: todos.isEmpty
                ? const Center(child: Text('Задач пока нет'))
                : ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      return todoCard(todos[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget todoCard(Todo todo) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (value) {
            setState(() {
              todo.isCompleted = !todo.isCompleted;
            });
          },
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: todo.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Text('Создана: ${formatDate(todo.createdAt)}'),
        onTap: () => openForm(todo),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                todo.isFavorite ? Icons.star : Icons.star_border,
                color: todo.isFavorite ? Colors.amber : Colors.grey,
              ),
              onPressed: () => toggleFavorite(todo),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => deleteTodo(todo.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget filterButton(String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(name),
        selected: filter == name,
        onSelected: (selected) {
          setState(() {
            filter = name;
          });
        },
      ),
    );
  }
}
