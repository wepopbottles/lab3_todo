# Список задач

> **Лабораторная работа по дисциплине «Рефакторинг программного обеспечения»**

## Описание проекта

Flutter-приложение для создания, редактирования и удаления задач. Задачи можно отмечать выполненными, добавлять в избранное, искать по названию, фильтровать по статусу и сортировать по дате или названию. Репозиторий хранит задачи в памяти.

**Цель работы** — восстановить исходную архитектуру, выявить запахи кода и проверить поведение приложения тестами до и после рефакторинга.

## Диаграммы классов

### Было

Диаграмма охватывает все семь классов приложения в `lib/` на первом коммите `2d9edfc`. Точка входа показана для контекста.

```mermaid
classDiagram
    direction LR
    class EntryPoint {
        <<function>>
        main()
    }
    class TodoApp
    class TodoScreen
    class TodoScreenState["_TodoScreenState"] {
        String filter
        String sortBy
        getVisibleTodos()
    }
    class TodoFormScreen
    class TodoFormScreenState["_TodoFormScreenState"] {
        selectDate()
        saveTodo()
    }
    class TodoRepository {
        List~Todo~ todos
        add(todo)
        update(todo)
        delete(id)
    }
    class Todo {
        int id
        String title
        String description
        DateTime createdAt
        DateTime? dueDate
        bool isCompleted
        bool isFavorite
    }

    EntryPoint ..> TodoApp : запускает
    TodoApp ..> TodoScreen : открывает
    TodoScreen ..> TodoScreenState : создаёт
    TodoScreenState *-- TodoRepository : хранит репозиторий
    TodoRepository --> Todo : хранит задачи
    TodoScreenState ..> TodoFormScreen : открывает форму
    TodoFormScreen ..> TodoFormScreenState : создаёт
    TodoFormScreen ..> Todo : принимает задачу для редактирования
    TodoFormScreenState ..> Todo : возвращает сохранённую задачу
```

`_TodoScreenState` читает задачи из репозитория, применяет поиск, фильтрацию и сортировку. Форма возвращает созданную или отредактированную задачу, а экран передаёт её репозиторию.

[Исходники диаграммы](https://github.com/wepopbottles/lab3_todo/tree/2d9edfccd415ee5b2c90fcb3220465a9e9b22c5c/lib)

## Инструкция по запуску

### Требования

- Flutter SDK с Dart 3.13.7 или совместимой версией Dart 3
- Устройство, эмулятор или браузер из списка `flutter devices`

### Запуск

```bash
git clone https://github.com/wepopbottles/lab3_todo.git
cd lab3_todo
flutter pub get
flutter run
```

### Проверка

```bash
flutter test
flutter analyze
```
