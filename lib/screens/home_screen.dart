import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';
import 'edit_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Текущие'),
            Tab(text: 'Выполненные'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TodoListView(showCompleted: false),
          _TodoListView(showCompleted: true),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).pushNamed(EditTodoScreen.routeName);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TodoListView extends StatelessWidget {
  final bool showCompleted;
  const _TodoListView({required this.showCompleted});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, _) {
        final List<Todo> items = showCompleted
            ? provider.completed
            : provider.current;
        if (items.isEmpty) {
          return Center(
            child: Text(
              showCompleted
                  ? 'Нет выполненных задач'
                  : 'Нет запланированных задач',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, index) {
            final todo = items[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                onTap: () async {
                  await Navigator.of(
                    context,
                  ).pushNamed(EditTodoScreen.routeName, arguments: todo);
                },
                leading: Checkbox(
                  value: todo.isDone,
                  onChanged: (v) {
                    if (v != null) {
                      context.read<TodoProvider>().toggleDone(todo.id, v);
                    }
                  },
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                subtitle: _Subtitle(todo: todo),
                trailing: const Icon(Icons.chevron_right),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 0),
          itemCount: items.length,
        );
      },
    );
  }
}

class _Subtitle extends StatelessWidget {
  final Todo todo;
  const _Subtitle({required this.todo});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TodoProvider>();
    final subs = provider.subtasksOf(todo.id);
    final int done = subs.where((s) => s.isDone).length;
    final String? dateStr = todo.dueAt != null
        ? _formatDateTime(todo.dueAt!)
        : null;

    final List<Widget> rows = [];
    if (todo.description != null && todo.description!.trim().isNotEmpty) {
      rows.add(
        Text(todo.description!, maxLines: 2, overflow: TextOverflow.ellipsis),
      );
    }
    if (dateStr != null || subs.isNotEmpty) {
      rows.add(const SizedBox(height: 4));
      rows.add(
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (dateStr != null) _Chip(icon: Icons.schedule, label: dateStr),
            if (subs.isNotEmpty)
              _Chip(icon: Icons.checklist, label: '$done/${subs.length}'),
          ],
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  String _formatDateTime(DateTime dt) {
    final String dd = dt.day.toString().padLeft(2, '0');
    final String mm = dt.month.toString().padLeft(2, '0');
    final String yyyy = dt.year.toString();
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String min = dt.minute.toString().padLeft(2, '0');
    return '$dd.$mm.$yyyy $hh:$min';
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 14), const SizedBox(width: 6), Text(label)],
      ),
    );
  }
}
