import 'package:flutter/foundation.dart';

import '../models/todo.dart';
import '../services/todo_storage.dart';

class TodoProvider extends ChangeNotifier {
  final TodoStorage _storage = TodoStorage();
  final List<Todo> _todos = <Todo>[];

  List<Todo> get all => List.unmodifiable(_todos);
  List<Todo> get topLevel =>
      _todos.where((t) => t.parentId == null).toList(growable: false);
  List<Todo> get current =>
      topLevel.where((t) => !t.isDone).toList(growable: false);
  List<Todo> get completed =>
      topLevel.where((t) => t.isDone).toList(growable: false);
  List<Todo> subtasksOf(String parentId) =>
      _todos.where((t) => t.parentId == parentId).toList(growable: false);

  Future<void> loadTodos() async {
    final loaded = await _storage.load();
    _todos
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.save(_todos);
  }

  Future<void> addTodo(Todo todo) async {
    _todos.insert(0, todo);
    await _persist();
    notifyListeners();
  }

  Future<void> updateTodo(Todo updated) async {
    final int index = _todos.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      updated.updatedAt = DateTime.now();
      _todos[index] = updated;
      if (updated.parentId != null) {
        _recalculateParentCompletion(updated.parentId!);
      } else {
        if (updated.isDone) {
          _setAllChildrenDone(updated.id, true);
        }
      }
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteById(String id) async {
    final List<String> queue = <String>[id];
    while (queue.isNotEmpty) {
      final String currentId = queue.removeLast();
      final children = _todos
          .where((t) => t.parentId == currentId)
          .map((e) => e.id)
          .toList();
      queue.addAll(children);
      _todos.removeWhere((t) => t.id == currentId);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> toggleDone(String id, bool value) async {
    final int index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final Todo t = _todos[index];
      _todos[index] = Todo(
        id: t.id,
        title: t.title,
        description: t.description,
        isDone: value,
        parentId: t.parentId,
        dueAt: t.dueAt,
        createdAt: t.createdAt,
        updatedAt: DateTime.now(),
      );
      if (t.parentId == null) {
        _setAllChildrenDone(t.id, value);
      } else {
        _recalculateParentCompletion(t.parentId!);
      }
      await _persist();
      notifyListeners();
    }
  }

  Future<void> addSubtask(String parentId, Todo subtask) async {
    _todos.insert(
      0,
      Todo(
        id: subtask.id,
        title: subtask.title,
        description: subtask.description,
        parentId: parentId,
        dueAt: subtask.dueAt,
        isDone: subtask.isDone,
        createdAt: subtask.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
    _recalculateParentCompletion(parentId);
    await _persist();
    notifyListeners();
  }

  void _setAllChildrenDone(String parentId, bool value) {
    for (int i = 0; i < _todos.length; i++) {
      final t = _todos[i];
      if (t.parentId == parentId) {
        _todos[i] = Todo(
          id: t.id,
          title: t.title,
          description: t.description,
          parentId: t.parentId,
          dueAt: t.dueAt,
          isDone: value,
          createdAt: t.createdAt,
          updatedAt: DateTime.now(),
        );
        _setAllChildrenDone(t.id, value);
      }
    }
  }

  void _recalculateParentCompletion(String parentId) {
    final parentIndex = _todos.indexWhere((t) => t.id == parentId);
    if (parentIndex == -1) return;
    final children = subtasksOf(parentId);
    final bool allDone = children.isNotEmpty && children.every((c) => c.isDone);
    final p = _todos[parentIndex];
    _todos[parentIndex] = Todo(
      id: p.id,
      title: p.title,
      description: p.description,
      parentId: p.parentId,
      dueAt: p.dueAt,
      isDone: allDone ? true : (children.isEmpty ? p.isDone : false),
      createdAt: p.createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
