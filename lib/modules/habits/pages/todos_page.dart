import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/todo.dart';
import '../utils/smart_date.dart';
import '../providers/todo_provider.dart';
import '../services/widget_service.dart';

class TodosPage extends ConsumerWidget {
  const TodosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('To-dos')),
      body: todos.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin tareas todavía'));
          }
          final projects = <String, List<Todo>>{};
          for (final t in list) {
            projects.putIfAbsent(t.project, () => []).add(t);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final entry in projects.entries) ...[
                if (entry.key.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                for (final t in entry.value) _TodoTile(todo: t),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context, ref, null),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TodoTile extends ConsumerWidget {
  const _TodoTile({required this.todo});
  final Todo todo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: GestureDetector(
          onTap: () async {
            await ref.read(todoRepositoryProvider).update(
              todo.copyWith(done: !todo.done),
            );
            ref.invalidate(todosProvider);
            final todos = ref.read(todosProvider).asData?.value ?? [];
            WidgetService.instance.updateTodos(todos);
          },
          child: Icon(
            todo.done ? LucideIcons.checkCircle : LucideIcons.circle,
            color: todo.done ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : null,
            fontWeight: todo.pinned ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        subtitle: todo.dueDate == null && todo.tags.isEmpty
            ? null
            : Text(
                [
                  if (todo.dueDate != null) todo.dueDate!,
                  if (todo.tags.isNotEmpty) todo.tags.join(', '),
                ].join(' · '),
              ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'edit') {
              _showEditor(context, ref, todo);
            } else if (v == 'delete' && todo.id != null) {
              await ref.read(todoRepositoryProvider).delete(todo.id!);
              ref.invalidate(todosProvider);
            final todos = ref.read(todosProvider).asData?.value ?? [];
            WidgetService.instance.updateTodos(todos);
            } else if (v == 'pin') {
              await ref.read(todoRepositoryProvider).update(
                todo.copyWith(pinned: !todo.pinned),
              );
              ref.invalidate(todosProvider);
            final todos = ref.read(todosProvider).asData?.value ?? [];
            WidgetService.instance.updateTodos(todos);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(value: 'pin', child: Text('Fijar/Desfijar')),
            PopupMenuItem(value: 'delete', child: Text('Borrar')),
          ],
        ),
      ),
    );
  }
}

void _showEditor(BuildContext context, WidgetRef ref, Todo? existing) {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  final projectCtrl = TextEditingController(text: existing?.project ?? '');
  final tagsCtrl = TextEditingController(text: existing?.tags.join(', ') ?? '');
  final dueCtrl = TextEditingController(text: existing?.dueDate ?? '');
  String repeat = existing?.repeat ?? '';
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(existing == null ? 'Nueva tarea' : 'Editar tarea'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) {
                  final smart = parseSmartDate(v);
                  if (smart != null) {
                    setState(() {
                      if (smart.date != null) dueCtrl.text = smart.date!;
                      if (smart.repeat != null) repeat = smart.repeat!;
                    });
                  }
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: projectCtrl,
                decoration: const InputDecoration(
                  labelText: 'Proyecto',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: tagsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Etiquetas (separadas por coma)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dueCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fecha (ej. mañana, 2027-01-15)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: repeat.isEmpty ? null : repeat,
                decoration: const InputDecoration(
                  labelText: 'Repetición',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Ninguna')),
                  DropdownMenuItem(value: 'daily', child: Text('Diaria')),
                  DropdownMenuItem(value: 'weekly', child: Text('Semanal')),
                  DropdownMenuItem(value: 'monthly', child: Text('Mensual')),
                ],
                onChanged: (v) => setState(() => repeat = v ?? ''),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              final repo = ref.read(todoRepositoryProvider);
              final todo = Todo(
                id: existing?.id,
                title: title,
                notes: notesCtrl.text.trim(),
                project: projectCtrl.text.trim(),
                tags: tagsCtrl.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList(),
                done: existing?.done ?? false,
                dueDate: dueCtrl.text.trim().isEmpty
                    ? null
                    : dueCtrl.text.trim(),
                repeat: repeat,
                pinned: existing?.pinned ?? false,
                createdAt: existing?.createdAt ??
                    DateTime.now().toIso8601String(),
              );
              if (existing == null) {
                await repo.insert(todo);
              } else {
                await repo.update(todo);
              }
              ref.invalidate(todosProvider);
            final todos = ref.read(todosProvider).asData?.value ?? [];
            WidgetService.instance.updateTodos(todos);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
}
