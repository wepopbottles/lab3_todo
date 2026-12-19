import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../models/todo_selection.dart';
import '../repositories/todo_repository.dart';
import 'todo_form_screen.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final repository = TodoRepository();

  TodoFilter filter = TodoFilter.all;
  String searchQuery = '';
  TodoSort sortBy = TodoSort.date;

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
      repository.updateStatus(todo.id, isFavorite: !todo.isFavorite);
    });
  }

  @override
  Widget build(BuildContext context) {
    final todos = selectTodos(
      repository.todos,
      filter: filter,
      searchQuery: searchQuery,
      sortBy: sortBy,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Мои задачи'), centerTitle: true),
      body: Column(
        children: [
          _buildSearch(),
          _buildFilters(),
          _buildSort(),
          Expanded(child: _buildTaskList(todos)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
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
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in TodoFilter.values) filterButton(option),
        ],
      ),
    );
  }

  Widget _buildSort() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('Сортировка:'),
          const SizedBox(width: 12),
          DropdownButton<TodoSort>(
            value: sortBy,
            items: [
              for (final option in TodoSort.values)
                DropdownMenuItem(value: option, child: Text(option.label)),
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
    );
  }

  Widget _buildTaskList(List<Todo> todos) {
    return todos.isEmpty
        ? const Center(child: Text('Задач пока нет'))
        : ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              return todoCard(todos[index]);
            },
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
              repository.updateStatus(todo.id, isCompleted: value);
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

  Widget filterButton(TodoFilter option) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(option.label),
        selected: filter == option,
        onSelected: (selected) {
          setState(() {
            filter = option;
          });
        },
      ),
    );
  }
}
