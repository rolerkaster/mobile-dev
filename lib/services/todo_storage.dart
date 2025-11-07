import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

class TodoStorage {
  static const String _key = 'todos';

  Future<List<Todo>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);
    if (jsonString == null || jsonString.isEmpty) {
      return <Todo>[];
    }
    try {
      final List<dynamic> raw = jsonDecode(jsonString) as List<dynamic>;
      return raw
          .whereType<Map<String, dynamic>>()
          .map((e) => Todo.fromMap(e))
          .toList(growable: true);
    } catch (_) {
      return <Todo>[];
    }
  }

  Future<void> save(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = jsonEncode(todos.map((t) => t.toMap()).toList());
    await prefs.setString(_key, jsonString);
  }
}
