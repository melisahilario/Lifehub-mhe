#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def w(rel, content):
    p = ROOT / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(content, encoding="utf-8")
    print("escrito:", p)

def main():
    # 1. todo.dart
    w("lib/modules/habits/models/todo.dart", NL.join([
        "class Todo {",
        "  Todo({",
        "    this.id,",
        "    required this.title,",
        "    this.notes = '',",
        "    this.project = '',",
        "    this.tags = const [],",
        "    this.done = false,",
        "    this.dueDate,",
        "    this.repeat = '', // '', daily, weekly, monthly",
        "    this.pinned = false,",
        "    required this.createdAt,",
        "  });",
        "",
        "  final int? id;",
        "  final String title;",
        "  final String notes;",
        "  final String project;",
        "  final List<String> tags;",
        "  final bool done;",
        "  final String? dueDate;",
        "  final String repeat;",
        "  final bool pinned;",
        "  final String createdAt;",
        "",
        "  Todo copyWith({",
        "    String? title,",
        "    String? notes,",
        "    String? project,",
        "    List<String>? tags,",
        "    bool? done,",
        "    String? dueDate,",
        "    String? repeat,",
        "    bool? pinned,",
        "  }) => Todo(",
        "    id: id,",
        "    title: title ?? this.title,",
        "    notes: notes ?? this.notes,",
        "    project: project ?? this.project,",
        "    tags: tags ?? this.tags,",
        "    done: done ?? this.done,",
        "    dueDate: dueDate ?? this.dueDate,",
        "    repeat: repeat ?? this.repeat,",
        "    pinned: pinned ?? this.pinned,",
        "    createdAt: createdAt,",
        "  );",
        "",
        "  Map<String, Object?> toMap() => {",
        "    if (id != null) 'id': id,",
        "    'title': title,",
        "    'notes': notes,",
        "    'project': project,",
        "    'tags': tags.join(','),",
        "    'done': done ? 1 : 0,",
        "    'dueDate': dueDate,",
        "    'repeat': repeat,",
        "    'pinned': pinned ? 1 : 0,",
        "    'createdAt': createdAt,",
        "  };",
        "",
        "  factory Todo.fromMap(Map<String, Object?> m) => Todo(",
        "    id: (m['id'] as num?)?.toInt(),",
        "    title: m['title'] as String,",
        "    notes: (m['notes'] ?? '') as String,",
        "    project: (m['project'] ?? '') as String,",
        "    tags: (m['tags'] as String? ?? '')",
        "        .split(',')",
        "        .where((e) => e.trim().isNotEmpty)",
        "        .toList(),",
        "    done: (m['done'] as num? ?? 0) == 1,",
        "    dueDate: m['dueDate'] as String?,",
        "    repeat: (m['repeat'] ?? '') as String,",
        "    pinned: (m['pinned'] as num? ?? 0) == 1,",
        "    createdAt: m['createdAt'] as String,",
        "  );",
        "}",
        "",
    ]))

    # 2. todo_repository.dart
    w("lib/modules/habits/data/todo_repository.dart", NL.join([
        "import 'package:sqflite/sqflite.dart';",
        "import '../../../core/db/app_database.dart';",
        "import '../models/todo.dart';",
        "",
        "class TodoRepository {",
        "  Future<List<Todo>> all() async {",
        "    final db = await AppDatabase.instance.db;",
        "    final rows = await db.query('todos', orderBy: 'pinned DESC, createdAt DESC');",
        "    return rows.map(Todo.fromMap).toList();",
        "  }",
        "",
        "  Future<int> insert(Todo t) async {",
        "    final db = await AppDatabase.instance.db;",
        "    return db.insert('todos', t.toMap());",
        "  }",
        "",
        "  Future<void> update(Todo t) async {",
        "    final db = await AppDatabase.instance.db;",
        "    if (t.id == null) return;",
        "    await db.update('todos', t.toMap(), where: 'id = ?', whereArgs: [t.id]);",
        "  }",
        "",
        "  Future<void> delete(int id) async {",
        "    final db = await AppDatabase.instance.db;",
        "    await db.delete('todos', where: 'id = ?', whereArgs: [id]);",
        "  }",
        "}",
        "",
    ]))

    # 3. todo_provider.dart
    w("lib/modules/habits/providers/todo_provider.dart", NL.join([
        "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        "import '../data/todo_repository.dart';",
        "import '../models/todo.dart';",
        "",
        "final todoRepositoryProvider = Provider((ref) => TodoRepository());",
        "",
        "final todosProvider = FutureProvider<List<Todo>>((ref) async {",
        "  return ref.read(todoRepositoryProvider).all();",
        "});",
        "",
    ]))

    # 4. todos_page.dart
    w("lib/modules/habits/pages/todos_page.dart", NL.join([
        "import 'package:flutter/material.dart';",
        "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        "import 'package:lucide_icons_flutter/lucide_icons.dart';",
        "import '../models/todo.dart';",
        "import '../providers/todo_provider.dart';",
        "",
        "class TodosPage extends ConsumerWidget {",
        "  const TodosPage({super.key});",
        "",
        "  @override",
        "  Widget build(BuildContext context, WidgetRef ref) {",
        "    final todos = ref.watch(todosProvider);",
        "    return Scaffold(",
        "      appBar: AppBar(title: const Text('To-dos')),",
        "      body: todos.when(",
        "        data: (list) {",
        "          if (list.isEmpty) {",
        "            return const Center(child: Text('Sin tareas todavía'));",
        "          }",
        "          final projects = <String, List<Todo>>{};",
        "          for (final t in list) {",
        "            projects.putIfAbsent(t.project, () => []).add(t);",
        "          }",
        "          return ListView(",
        "            padding: const EdgeInsets.all(16),",
        "            children: [",
        "              for (final entry in projects.entries) ...[",
        "                if (entry.key.isNotEmpty)",
        "                  Padding(",
        "                    padding: const EdgeInsets.only(top: 8, bottom: 4),",
        "                    child: Text(",
        "                      entry.key,",
        "                      style: const TextStyle(",
        "                        fontSize: 13,",
        "                        fontWeight: FontWeight.w700,",
        "                      ),",
        "                    ),",
        "                  ),",
        "                for (final t in entry.value) _TodoTile(todo: t),",
        "              ],",
        "            ],",
        "          );",
        "        },",
        "        loading: () => const Center(child: CircularProgressIndicator()),",
        "        error: (e, _) => Center(child: Text('Error: $e')),",
        "      ),",
        "      floatingActionButton: FloatingActionButton(",
        "        onPressed: () => _showEditor(context, ref, null),",
        "        child: const Icon(Icons.add),",
        "      ),",
        "    );",
        "  }",
        "}",
        "",
        "class _TodoTile extends ConsumerWidget {",
        "  const _TodoTile({required this.todo});",
        "  final Todo todo;",
        "",
        "  @override",
        "  Widget build(BuildContext context, WidgetRef ref) {",
        "    final scheme = Theme.of(context).colorScheme;",
        "    return Card(",
        "      margin: const EdgeInsets.only(bottom: 8),",
        "      child: ListTile(",
        "        leading: GestureDetector(",
        "          onTap: () async {",
        "            await ref.read(todoRepositoryProvider).update(",
        "              todo.copyWith(done: !todo.done),",
        "            );",
        "            ref.invalidate(todosProvider);",
        "          },",
        "          child: Icon(",
        "            todo.done ? LucideIcons.checkCircle : LucideIcons.circle,",
        "            color: todo.done ? scheme.primary : scheme.onSurfaceVariant,",
        "          ),",
        "        ),",
        "        title: Text(",
        "          todo.title,",
        "          style: TextStyle(",
        "            decoration: todo.done ? TextDecoration.lineThrough : null,",
        "            fontWeight: todo.pinned ? FontWeight.w800 : FontWeight.w600,",
        "          ),",
        "        ),",
        "        subtitle: todo.dueDate == null && todo.tags.isEmpty",
        "            ? null",
        "            : Text(",
        "                [",
        "                  if (todo.dueDate != null) todo.dueDate!,",
        "                  if (todo.tags.isNotEmpty) todo.tags.join(', '),",
        "                ].join(' · '),",
        "              ),",
        "        trailing: PopupMenuButton<String>(",
        "          onSelected: (v) async {",
        "            if (v == 'edit') {",
        "              _showEditor(context, ref, todo);",
        "            } else if (v == 'delete' && todo.id != null) {",
        "              await ref.read(todoRepositoryProvider).delete(todo.id!);",
        "              ref.invalidate(todosProvider);",
        "            } else if (v == 'pin') {",
        "              await ref.read(todoRepositoryProvider).update(",
        "                todo.copyWith(pinned: !todo.pinned),",
        "              );",
        "              ref.invalidate(todosProvider);",
        "            }",
        "          },",
        "          itemBuilder: (_) => const [",
        "            PopupMenuItem(value: 'edit', child: Text('Editar')),",
        "            PopupMenuItem(value: 'pin', child: Text('Fijar/Desfijar')),",
        "            PopupMenuItem(value: 'delete', child: Text('Borrar')),",
        "          ],",
        "        ),",
        "      ),",
        "    );",
        "  }",
        "}",
        "",
        "void _showEditor(BuildContext context, WidgetRef ref, Todo? existing) {",
        "  final titleCtrl = TextEditingController(text: existing?.title ?? '');",
        "  final notesCtrl = TextEditingController(text: existing?.notes ?? '');",
        "  final projectCtrl = TextEditingController(text: existing?.project ?? '');",
        "  final tagsCtrl = TextEditingController(text: existing?.tags.join(', ') ?? '');",
        "  final dueCtrl = TextEditingController(text: existing?.dueDate ?? '');",
        "  String repeat = existing?.repeat ?? '';",
        "  showDialog(",
        "    context: context,",
        "    builder: (ctx) => StatefulBuilder(",
        "      builder: (ctx, setState) => AlertDialog(",
        "        title: Text(existing == null ? 'Nueva tarea' : 'Editar tarea'),",
        "        content: SingleChildScrollView(",
        "          child: Column(",
        "            mainAxisSize: MainAxisSize.min,",
        "            children: [",
        "              TextField(",
        "                controller: titleCtrl,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Título',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "              ),",
        "              const SizedBox(height: 8),",
        "              TextField(",
        "                controller: notesCtrl,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Notas',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "              ),",
        "              const SizedBox(height: 8),",
        "              TextField(",
        "                controller: projectCtrl,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Proyecto',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "              ),",
        "              const SizedBox(height: 8),",
        "              TextField(",
        "                controller: tagsCtrl,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Etiquetas (separadas por coma)',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "              ),",
        "              const SizedBox(height: 8),",
        "              TextField(",
        "                controller: dueCtrl,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Fecha (ej. mañana, 2027-01-15)',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "              ),",
        "              const SizedBox(height: 8),",
        "              DropdownButtonFormField<String>(",
        "                value: repeat.isEmpty ? null : repeat,",
        "                decoration: const InputDecoration(",
        "                  labelText: 'Repetición',",
        "                  border: OutlineInputBorder(),",
        "                ),",
        "                items: const [",
        "                  DropdownMenuItem(value: '', child: Text('Ninguna')),",
        "                  DropdownMenuItem(value: 'daily', child: Text('Diaria')),",
        "                  DropdownMenuItem(value: 'weekly', child: Text('Semanal')),",
        "                  DropdownMenuItem(value: 'monthly', child: Text('Mensual')),",
        "                ],",
        "                onChanged: (v) => setState(() => repeat = v ?? ''),",
        "              ),",
        "            ],",
        "          ),",
        "        ),",
        "        actions: [",
        "          TextButton(",
        "            onPressed: () => Navigator.pop(ctx),",
        "            child: const Text('Cancelar'),",
        "          ),",
        "          TextButton(",
        "            onPressed: () async {",
        "              final title = titleCtrl.text.trim();",
        "              if (title.isEmpty) return;",
        "              final repo = ref.read(todoRepositoryProvider);",
        "              final todo = Todo(",
        "                id: existing?.id,",
        "                title: title,",
        "                notes: notesCtrl.text.trim(),",
        "                project: projectCtrl.text.trim(),",
        "                tags: tagsCtrl.text",
        "                    .split(',')",
        "                    .map((e) => e.trim())",
        "                    .where((e) => e.isNotEmpty)",
        "                    .toList(),",
        "                done: existing?.done ?? false,",
        "                dueDate: dueCtrl.text.trim().isEmpty",
        "                    ? null",
        "                    : dueCtrl.text.trim(),",
        "                repeat: repeat,",
        "                pinned: existing?.pinned ?? false,",
        "                createdAt: existing?.createdAt ??",
        "                    DateTime.now().toIso8601String(),",
        "              );",
        "              if (existing == null) {",
        "                await repo.insert(todo);",
        "              } else {",
        "                await repo.update(todo);",
        "              }",
        "              ref.invalidate(todosProvider);",
        "              if (ctx.mounted) Navigator.pop(ctx);",
        "            },",
        "            child: const Text('Guardar'),",
        "          ),",
        "        ],",
        "      ),",
        "    ),",
        "  );",
        "}",
        "",
    ]))

    # 5. app_database.dart -> tabla todos + version 8
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "CREATE TABLE todos" not in t:
            t = t.replace("version: 7,", "version: 8,")
            old_end = (
                "        await db.execute('''" + NL +
                "          CREATE TABLE focus_sessions (" + NL +
                "            id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                "            habitId TEXT," + NL +
                "            startedAt TEXT NOT NULL," + NL +
                "            endedAt TEXT NOT NULL," + NL +
                "            minutes INTEGER NOT NULL," + NL +
                "            kind TEXT NOT NULL DEFAULT 'free'" + NL +
                "          )" + NL +
                "        ''');" + NL +
                "      },"
            )
            new_end = (
                "        await db.execute('''" + NL +
                "          CREATE TABLE focus_sessions (" + NL +
                "            id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                "            habitId TEXT," + NL +
                "            startedAt TEXT NOT NULL," + NL +
                "            endedAt TEXT NOT NULL," + NL +
                "            minutes INTEGER NOT NULL," + NL +
                "            kind TEXT NOT NULL DEFAULT 'free'" + NL +
                "          )" + NL +
                "        ''');" + NL +
                "        await db.execute('''" + NL +
                "          CREATE TABLE todos (" + NL +
                "            id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                "            title TEXT NOT NULL," + NL +
                "            notes TEXT NOT NULL DEFAULT ''," + NL +
                "            project TEXT NOT NULL DEFAULT ''," + NL +
                "            tags TEXT NOT NULL DEFAULT ''," + NL +
                "            done INTEGER NOT NULL DEFAULT 0," + NL +
                "            dueDate TEXT," + NL +
                "            repeat TEXT NOT NULL DEFAULT ''," + NL +
                "            pinned INTEGER NOT NULL DEFAULT 0," + NL +
                "            createdAt TEXT NOT NULL" + NL +
                "          )" + NL +
                "        ''');" + NL +
                "      },"
            )
            t = t.replace(old_end, new_end)
            if "oldVersion < 8" not in t:
                t = t.replace(
                    "        if (oldVersion < 7) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE focus_sessions (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              habitId TEXT," + NL +
                    "              startedAt TEXT NOT NULL," + NL +
                    "              endedAt TEXT NOT NULL," + NL +
                    "              minutes INTEGER NOT NULL," + NL +
                    "              kind TEXT NOT NULL DEFAULT 'free'" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }",
                    "        if (oldVersion < 7) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE focus_sessions (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              habitId TEXT," + NL +
                    "              startedAt TEXT NOT NULL," + NL +
                    "              endedAt TEXT NOT NULL," + NL +
                    "              minutes INTEGER NOT NULL," + NL +
                    "              kind TEXT NOT NULL DEFAULT 'free'" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }" + NL +
                    "        if (oldVersion < 8) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE todos (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              title TEXT NOT NULL," + NL +
                    "              notes TEXT NOT NULL DEFAULT ''," + NL +
                    "              project TEXT NOT NULL DEFAULT ''," + NL +
                    "              tags TEXT NOT NULL DEFAULT ''," + NL +
                    "              done INTEGER NOT NULL DEFAULT 0," + NL +
                    "              dueDate TEXT," + NL +
                    "              repeat TEXT NOT NULL DEFAULT ''," + NL +
                    "              pinned INTEGER NOT NULL DEFAULT 0," + NL +
                    "              createdAt TEXT NOT NULL" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (tabla todos + version 8)")

    # 6. main.dart -> pestaña To-dos
    p = ROOT / "lib/main.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "TodosPage" not in t:
            t = t.replace(
                "import 'modules/habits/pages/focus_page.dart';",
                "import 'modules/habits/pages/focus_page.dart';" + NL +
                "import 'modules/habits/pages/todos_page.dart';",
            )
            t = t.replace(
                "      FocusPage()," + NL +
                "      SettingsPage(),",
                "      FocusPage()," + NL +
                "      TodosPage()," + NL +
                "      SettingsPage(),",
            )
            t = t.replace(
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.timer_outlined)," + NL +
                "            label: 'Foco'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.settings_outlined)," + NL +
                "            label: 'Ajustes'," + NL +
                "          ),",
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.timer_outlined)," + NL +
                "            label: 'Foco'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.checklist_outlined)," + NL +
                "            label: 'To-dos'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.settings_outlined)," + NL +
                "            label: 'Ajustes'," + NL +
                "          ),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: main.dart (pestaña To-dos)")

    print(NL + "To-dos completos: modelo + repo + provider + página + tabla + pestaña.")

if __name__ == "__main__":
    main()
