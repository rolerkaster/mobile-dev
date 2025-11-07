import 'dart:convert';

class Todo {
  final String id;
  String title;
  String? description;
  bool isDone;
  String? parentId;
  DateTime? dueAt;
  final DateTime createdAt;
  DateTime updatedAt;

  Todo({
    required this.id,
    required this.title,
    this.description,
    this.isDone = false,
    this.parentId,
    this.dueAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Todo.newTodo({
    required String title,
    String? description,
    String? parentId,
    DateTime? dueAt,
  }) => Todo(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    title: title,
    description: description,
    parentId: parentId,
    dueAt: dueAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'isDone': isDone,
    'parentId': parentId,
    'dueAt': dueAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Todo.fromMap(Map<String, dynamic> map) => Todo(
    id: map['id'] as String,
    title: map['title'] as String,
    description: map['description'] as String?,
    isDone: map['isDone'] as bool? ?? false,
    parentId: map['parentId'] as String?,
    dueAt: DateTime.tryParse(map['dueAt'] as String? ?? ''),
    createdAt:
        DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );

  String toJson() => jsonEncode(toMap());
  factory Todo.fromJson(String source) =>
      Todo.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
