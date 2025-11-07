import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';

class EditTodoScreen extends StatefulWidget {
  static const String routeName = '/edit';
  const EditTodoScreen({super.key});

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _subTitleController = TextEditingController();
  Todo? _editing;
  DateTime? _dueAt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (_editing == null && args is Todo) {
      _editing = args;
      _titleController.text = _editing!.title;
      _descController.text = _editing!.description ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subTitleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = context.read<TodoProvider>();
    if (_editing == null) {
      await provider.addTodo(
        Todo.newTodo(
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          dueAt: _dueAt,
        ),
      );
    } else {
      await provider.updateTodo(
        Todo(
          id: _editing!.id,
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          isDone: _editing!.isDone,
          dueAt: _dueAt,
          createdAt: _editing!.createdAt,
          updatedAt: DateTime.now(),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final provider = context.read<TodoProvider>();
    if (_editing != null) {
      await provider.deleteById(_editing!.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = _editing != null;
    final provider = context.watch<TodoProvider>();
    final subtasks = _editing == null
        ? const <Todo>[]
        : provider.subtasksOf(_editing!.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать' : 'Новая задача'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: 'Удалить',
            ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
            tooltip: 'Сохранить',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Наименование задачи',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Введите наименование';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Описание (необязательно)',
                  ),
                  minLines: 3,
                  maxLines: 6,
                ),
                const SizedBox(height: 12),
                _DuePicker(
                  value: _dueAt,
                  onChanged: (dt) => setState(() => _dueAt = dt),
                ),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    Text(
                      'Подзадачи',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (isEditing) ...[
                  for (final s in subtasks)
                    Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: s.isDone,
                          onChanged: (v) {
                            if (v != null) {
                              provider.toggleDone(s.id, v);
                            }
                          },
                        ),
                        title: Text(s.title),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await provider.deleteById(s.id);
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subTitleController,
                          decoration: const InputDecoration(
                            labelText: 'Новая подзадача',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () async {
                          final text = _subTitleController.text.trim();
                          if (text.isEmpty || _editing == null) return;
                          await provider.addSubtask(
                            _editing!.id,
                            Todo.newTodo(title: text),
                          );
                          _subTitleController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Добавить'),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'Сохраните задачу, чтобы добавлять подзадачи',
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuePicker extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  const _DuePicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(value == null ? 'Выбрать дату' : _formatDate(value!)),
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? now,
                firstDate: DateTime(now.year - 2),
                lastDate: DateTime(now.year + 5),
                locale: const Locale('ru'),
              );
              if (picked == null) return;
              final current = value ?? picked;
              onChanged(
                DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  current.hour,
                  current.minute,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.access_time),
            label: Text(value == null ? 'Выбрать время' : _formatTime(value!)),
            onPressed: () async {
              final now = TimeOfDay.now();
              final picked = await showTimePicker(
                context: context,
                initialTime: value != null
                    ? TimeOfDay.fromDateTime(value!)
                    : now,
              );
              if (picked == null) return;
              final date = value ?? DateTime.now();
              onChanged(
                DateTime(
                  date.year,
                  date.month,
                  date.day,
                  picked.hour,
                  picked.minute,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final yyyy = dt.year.toString();
    return '$dd.$mm.$yyyy';
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
