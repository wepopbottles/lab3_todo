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
    class EntryPoint["main()"]
    class TodoApp
    class TodoScreen
    class TodoScreenState["_TodoScreenState"]
    class TodoFormScreen
    class TodoFormScreenState["_TodoFormScreenState"]
    class TodoRepository
    class Todo

    EntryPoint ..> TodoApp
    TodoApp ..> TodoScreen
    TodoScreen ..> TodoScreenState
    TodoScreenState *-- TodoRepository
    TodoRepository --> Todo
    TodoScreenState ..> TodoFormScreen
    TodoFormScreen ..> TodoFormScreenState
    TodoFormScreen ..> Todo
    TodoFormScreenState ..> Todo
```

`_TodoScreenState` читает задачи из репозитория, применяет поиск, фильтрацию и сортировку. Форма возвращает созданную или отредактированную задачу, а экран передаёт её репозиторию.

[Исходники диаграммы](https://github.com/wepopbottles/lab3_todo/tree/2d9edfccd415ee5b2c90fcb3220465a9e9b22c5c/lib)

### Стало

Диаграмма показывает все классы приложения и основные связи на коммите `31595f7` из `final/refactored`.

```mermaid
classDiagram
    direction LR
    class EntryPoint["main()"]
    class TodoApp
    class TodoScreen
    class TodoScreenState["_TodoScreenState"]
    class TodoFormScreen
    class TodoFormScreenState["_TodoFormScreenState"]
    class TodoRepository {
        +updateStatus()
    }
    class Todo {
        +final bool isCompleted
        +final bool isFavorite
    }
    class TodoSelection["todo_selection.dart"] {
        <<module>>
        selectTodos()
    }
    class TodoFilter {
        <<enumeration>>
    }
    class TodoSort {
        <<enumeration>>
    }

    EntryPoint ..> TodoApp
    TodoApp ..> TodoScreen
    TodoScreen ..> TodoScreenState
    TodoScreenState *-- TodoRepository
    TodoRepository --> Todo
    TodoScreenState ..> TodoFormScreen
    TodoFormScreen ..> TodoFormScreenState
    TodoFormScreen ..> Todo
    TodoFormScreenState ..> Todo
    TodoScreenState ..> TodoSelection
    TodoSelection ..> TodoFilter
    TodoSelection ..> TodoSort
    TodoSelection ..> Todo
```

Экран передаёт задачи и выбранные параметры в `selectTodos()`. Функция применяет фильтр, поиск и сортировку, а экран отображает полученный список. `TodoRepository` предоставляет список только для чтения и меняет его через методы добавления, редактирования и удаления. Экран меняет статусы через `TodoRepository.updateStatus()`. Поля `Todo.isCompleted` и `Todo.isFavorite` доступны для чтения.

[Исходники итоговой системы](https://github.com/wepopbottles/lab3_todo/tree/31595f7501b7ce945ac808b034a253ce40a29eb3/lib)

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
