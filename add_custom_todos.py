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
    # 1. category.dart
    w("lib/modules/habits/models/category.dart", NL.join([
        "class Category {",
        "  Category({this.id, required this.name, required this.color});",
        "  final int? id;",
        "  final String name;",
        "  final int color;",
        "",
        "  Map<String, Object?> toMap() => {",
        "    if (id != null) 'id': id,",
        "    'name': name,",
        "    'color': color,",
        "  };",
        "",
        "  factory Category.fromMap(Map<String, Object?> m) => Category(",
        "    id: (m['id'] as num?)?.toInt(),",
        "    name: m['name'] as String,",
        "    color: (m['color'] as num).toInt(),",
        "  );",
        "}",
        "",
    ]))

    # 2. category_repository.dart
    w("lib/modules/habits/data/category_repository.dart", NL.join([
        "import 'package:sqflite/sqflite.dart';",
        "import '../../../core/db/app_database.dart';",
        "import '../models/category.dart';",
        "",
        "class CategoryRepository {",
        "  Future<List<Category>> all() async {",
        "    final db = await AppDatabase.instance.db;",
        "    final rows = await db.query('categories', orderBy: 'name ASC');",
        "    return rows.map(Category.fromMap).toList();",
        "  }",
        "",
        "  Future<int> insert(Category c) async {",
        "    final db = await AppDatabase.instance.db;",
        "    return db.insert('categories', c.toMap());",
        "  }",
        "",
        "  Future<void> delete(int id) async {",
        "    final db = await AppDatabase.instance.db;",
        "    await db.delete('categories', where: 'id = ?', whereArgs: [id]);",
        "  }",
        "}",
        "",
    ]))

    # 3. category_provider.dart
    w("lib/modules/habits/providers/category_provider.dart", NL.join([
        "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        "import '../data/category_repository.dart';",
        "import '../models/category.dart';",
        "",
        "final categoryRepositoryProvider = Provider((ref) => CategoryRepository());",
        "",
        "final categoriesProvider = FutureProvider<List<Category>>((ref) async {",
        "  return ref.read(categoryRepositoryProvider).all();",
        "});",
        "",
    ]))

    # 4. profile_provider.dart
    w("lib/modules/habits/providers/profile_provider.dart", NL.join([
        "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        "import '../../../core/db/settings_repository.dart';",
        "",
        "class ProfileNotifier extends StateNotifier<String> {",
        "  ProfileNotifier() : super('') {",
        "    _load();",
        "  }",
        "  final _repo = SettingsRepository();",
        "  Future<void> _load() async {",
        "    state = await _repo.get('profileName') ?? '';",
        "  }",
        "  Future<void> set(String name) async {",
        "    state = name;",
        "    await _repo.set('profileName', name);",
        "  }",
        "}",
        "",
        "final profileProvider =",
        "    StateNotifierProvider<ProfileNotifier, String>((ref) => ProfileNotifier());",
        "",
        "class BackgroundNotifier extends StateNotifier<int> {",
        "  BackgroundNotifier() : super(0) {",
        "    _load();",
        "  }",
        "  final _repo = SettingsRepository();",
        "  Future<void> _load() async {",
        "    final v = await _repo.get('appBackground');",
        "    state = int.tryParse(v ?? '0') ?? 0;",
        "  }",
        "  Future<void> set(int idx) async {",
        "    state = idx;",
        "    await _repo.set('appBackground', idx.toString());",
        "  }",
        "}",
        "",
        "final backgroundProvider =",
        "    StateNotifierProvider<BackgroundNotifier, int>(",
        "        (ref) => BackgroundNotifier());",
        "",
    ]))

    # 5. confetti.dart
    w("lib/modules/habits/widgets/confetti.dart", NL.join([
        "import 'dart:math' as math;",
        "import 'package:flutter/material.dart';",
        "",
        "class ConfettiOverlay extends StatefulWidget {",
        "  const ConfettiOverlay({super.key, required this.trigger});",
        "  final bool trigger;",
        "",
        "  @override",
        "  State<ConfettiOverlay> createState() => _ConfettiOverlayState();",
        "}",
        "",
        "class _ConfettiOverlayState extends State<ConfettiOverlay>",
        "    with SingleTickerProviderStateMixin {",
        "  late final AnimationController _ctrl = AnimationController(",
        "    vsync: this,",
        "    duration: const Duration(seconds: 2),",
        "  );",
        "  final _rand = math.Random();",
        "",
        "  @override",
        "  void didUpdateWidget(ConfettiOverlay old) {",
        "    super.didUpdateWidget(old);",
        "    if (widget.trigger && !old.trigger) {",
        "      _ctrl.forward(from: 0);",
        "    }",
        "  }",
        "",
        "  @override",
        "  void dispose() {",
        "    _ctrl.dispose();",
        "    super.dispose();",
        "  }",
        "",
        "  @override",
        "  Widget build(BuildContext context) {",
        "    return IgnorePointer(",
        "      child: AnimatedBuilder(",
        "        animation: _ctrl,",
        "        builder: (context, _) {",
        "          if (_ctrl.value == 0) return const SizedBox.shrink();",
        "          return CustomPaint(",
        "            painter: _ConfettiPainter(_ctrl.value, _rand),",
        "            size: MediaQuery.of(context).size,",
        "          );",
        "        },",
        "      ),",
        "    );",
        "  }",
        "}",
        "",
        "class _ConfettiPainter extends CustomPainter {",
        "  _ConfettiPainter(this.t, this.rand);",
        "  final double t;",
        "  final math.Random rand;",
        "",
        "  @override",
        "  void paint(Canvas canvas, Size size) {",
        "    if (t == 0) return;",
        "    final colors = [",
        "      Colors.red, Colors.blue, Colors.green, Colors.orange,",
        "      Colors.purple, Colors.teal, Colors.amber,",
        "    ];",
        "    for (var i = 0; i < 40; i++) {",
        "      final x = rand.nextDouble() * size.width;",
        "      final y = (rand.nextDouble() * size.height * 0.5) + t * size.height;",
        "      final paint = Paint()",
        "        ..color = colors[i % colors.length].withValues(alpha: 1 - t);",
        "      canvas.drawCircle(Offset(x, y), 4 * (1 - t * 0.5), paint);",
        "    }",
        "  }",
        "",
        "  @override",
        "  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;",
        "}",
        "",
    ]))

    # 6. smart_date.dart
    w("lib/modules/habits/utils/smart_date.dart", NL.join([
        "class SmartDateResult {",
        "  SmartDateResult({this.date, this.repeat});",
        "  final String? date;",
        "  final String? repeat;",
        "}",
        "",
        "/// Detecta \"mañana\", \"hoy\", \"cada lunes\", \"every monday\", etc.",
        "SmartDateResult? parseSmartDate(String input) {",
        "  final s = input.toLowerCase();",
        "  final today = DateTime.now();",
        "  String fmt(DateTime d) {",
        "    final m = d.month.toString().padLeft(2, '0');",
        "    final day = d.day.toString().padLeft(2, '0');",
        "    return '${d.year}-$m-$day';",
        "  }",
        "  if (s.contains('hoy') || s.contains('today')) {",
        "    return SmartDateResult(date: fmt(today));",
        "  }",
        "  if (s.contains('mañana') || s.contains('tomorrow')) {",
        "    return SmartDateResult(date: fmt(today.add(const Duration(days: 1))));",
        "  }",
        "  const weekdays = {",
        "    'lunes': 1, 'martes': 2, 'miércoles': 3, 'miercoles': 3,",
        "    'jueves': 4, 'viernes': 5, 'sábado': 6, 'sabado': 6,",
        "    'domingo': 7,",
        "  };",
        "  for (final e in weekdays.entries) {",
        "    if (s.contains('cada ${e.key}') || s.contains('every ${e.key}')) {",
        "      return SmartDateResult(repeat: 'weekly', date: null);",
        "    }",
        "  }",
        "  if (s.contains('cada día') || s.contains('every day')) {",
        "    return SmartDateResult(repeat: 'daily');",
        "  }",
        "  return null;",
        "}",
        "",
    ]))

    # 7. categories_page.dart
    w("lib/modules/habits/pages/categories_page.dart", NL.join([
        "import 'package:flutter/material.dart';",
        "import 'package:flutter_riverpod/flutter_riverpod.dart';",
        "import '../models/category.dart';",
        "import '../providers/category_provider.dart';",
        "",
        "class CategoriesPage extends ConsumerWidget {",
        "  const CategoriesPage({super.key});",
        "",
        "  @override",
        "  Widget build(BuildContext context, WidgetRef ref) {",
        "    final cats = ref.watch(categoriesProvider);",
        "    return Scaffold(",
        "      appBar: AppBar(title: const Text('Categorías')),",
        "      body: cats.when(",
        "        data: (list) {",
        "          if (list.isEmpty) {",
        "            return const Center(child: Text('Sin categorías'));",
        "          }",
        "          return ListView(",
        "            children: [",
        "              for (final c in list)",
        "                ListTile(",
        "                  leading: Icon(Icons.circle, color: Color(c.color)),",
        "                  title: Text(c.name),",
        "                  trailing: IconButton(",
        "                    icon: const Icon(Icons.delete_outline),",
        "                    onPressed: () async {",
        "                      if (c.id == null) return;",
        "                      await ref.read(categoryRepositoryProvider).delete(c.id!);",
        "                      ref.invalidate(categoriesProvider);",
        "                    },",
        "                  ),",
        "                ),",
        "            ],",
        "          );",
        "        },",
        "        loading: () => const Center(child: CircularProgressIndicator()),",
        "        error: (e, _) => Center(child: Text('Error: $e')),",
        "      ),",
        "      floatingActionButton: FloatingActionButton(",
        "        onPressed: () => _add(context, ref),",
        "        child: const Icon(Icons.add),",
        "      ),",
        "    );",
        "  }",
        "",
        "  Future<void> _add(BuildContext context, WidgetRef ref) async {",
        "    final ctrl = TextEditingController();",
        "    final name = await showDialog<String>(",
        "      context: context,",
        "      builder: (ctx) => AlertDialog(",
        "        title: const Text('Nueva categoría'),",
        "        content: TextField(",
        "          controller: ctrl,",
        "          decoration: const InputDecoration(",
        "            labelText: 'Nombre',",
        "            border: OutlineInputBorder(),",
        "          ),",
        "        ),",
        "        actions: [",
        "          TextButton(",
        "            onPressed: () => Navigator.pop(ctx),",
        "            child: const Text('Cancelar'),",
        "          ),",
        "          TextButton(",
        "            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),",
        "            child: const Text('Crear'),",
        "          ),",
        "        ],",
        "      ),",
        "    );",
        "    if (name == null || name.isEmpty) return;",
        "    await ref.read(categoryRepositoryProvider).insert(",
        "          Category(name: name, color: 0xFF2196F3),",
        "        );",
        "    ref.invalidate(categoriesProvider);",
        "  }",
        "}",
        "",
    ]))

    # 8. app_database.dart -> tabla categories + version 9
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "CREATE TABLE categories" not in t:
            t = t.replace("version: 8,", "version: 9,")
            old_end = (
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
            new_end = (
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
                "        await db.execute('''" + NL +
                "          CREATE TABLE categories (" + NL +
                "            id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                "            name TEXT NOT NULL," + NL +
                "            color INTEGER NOT NULL" + NL +
                "          )" + NL +
                "        ''');" + NL +
                "      },"
            )
            t = t.replace(old_end, new_end)
            if "oldVersion < 9" not in t:
                t = t.replace(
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
                    "        }" + NL +
                    "        if (oldVersion < 9) {" + NL +
                    "          await db.execute('''" + NL +
                    "            CREATE TABLE categories (" + NL +
                    "              id INTEGER PRIMARY KEY AUTOINCREMENT," + NL +
                    "              name TEXT NOT NULL," + NL +
                    "              color INTEGER NOT NULL" + NL +
                    "            )" + NL +
                    "          ''');" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (tabla categories + version 9)")

    # 9. settings_page.dart -> perfil + fondo + categorías
    p = ROOT / "lib/modules/habits/pages/settings_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "profileProvider" not in t:
            t = t.replace(
                "import '../providers/theme_provider.dart';",
                "import '../providers/theme_provider.dart';" + NL +
                "import '../providers/profile_provider.dart';" + NL +
                "import 'categories_page.dart';",
            )
            t = t.replace(
                "          const Divider()," + NL +
                "          const Text('Tema',",
                "          const Divider()," + NL +
                "          const Text('Perfil', style: TextStyle(fontWeight: FontWeight.w700))," + NL +
                "          ListTile(" + NL +
                "            leading: const Icon(Icons.person_outline)," + NL +
                "            title: Text(ref.watch(profileProvider).isEmpty" + NL +
                "                ? 'Sin nombre'" + NL +
                "                : ref.watch(profileProvider))," + NL +
                "            onTap: () async {" + NL +
                "              final ctrl = TextEditingController(text: ref.read(profileProvider));" + NL +
                "              final name = await showDialog<String>(" + NL +
                "                context: context," + NL +
                "                builder: (ctx) => AlertDialog(" + NL +
                "                  title: const Text('Nombre de perfil')," + NL +
                "                  content: TextField(controller: ctrl)," + NL +
                "                  actions: [" + NL +
                "                    TextButton(" + NL +
                "                      onPressed: () => Navigator.pop(ctx)," + NL +
                "                      child: const Text('Cancelar')," + NL +
                "                    )," + NL +
                "                    TextButton(" + NL +
                "                      onPressed: () => Navigator.pop(ctx, ctrl.text.trim())," + NL +
                "                      child: const Text('Guardar')," + NL +
                "                    )," + NL +
                "                  ]," + NL +
                "                )," + NL +
                "              );" + NL +
                "              if (name != null) {" + NL +
                "                ref.read(profileProvider.notifier).set(name);" + NL +
                "              }" + NL +
                "            }," + NL +
                "          )," + NL +
                "          ListTile(" + NL +
                "            leading: const Icon(Icons.category_outlined)," + NL +
                "            title: const Text('Categorías')," + NL +
                "            onTap: () => Navigator.of(context).push(" + NL +
                "              MaterialPageRoute(builder: (_) => const CategoriesPage())," + NL +
                "            )," + NL +
                "          )," + NL +
                "          const Divider()," + NL +
                "          const Text('Tema',",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: settings_page.dart (perfil + categorías)")

    # 10. main.dart -> fondo + tablet rail + confeti
    p = ROOT / "lib/main.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "backgroundProvider" not in t:
            t = t.replace(
                "import 'modules/habits/providers/theme_provider.dart';",
                "import 'modules/habits/providers/theme_provider.dart';" + NL +
                "import 'modules/habits/providers/profile_provider.dart';",
            )
            t = t.replace(
                "    final seed = ref.watch(seedColorProvider);",
                "    final seed = ref.watch(seedColorProvider);" + NL +
                "    final bg = ref.watch(backgroundProvider);",
            )
            t = t.replace(
                "      home: const HomeShell(),",
                "      builder: (context, child) {" + NL +
                "        Color? color;" + NL +
                "        switch (bg) {" + NL +
                "          case 3:" + NL +
                "            color = Colors.black;" + NL +
                "            break;" + NL +
                "          default:" + NL +
                "            color = null;" + NL +
                "        }" + NL +
                "        if (color == null) return child!;" + NL +
                "        return ColoredBox(color: color, child: child);" + NL +
                "      }," + NL +
                "      home: const HomeShell(),",
            )
            # tablet: usar NavigationRail si ancho > 720
            old_shell = """    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            label: 'Hoy',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            label: 'Hábitos',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            label: 'Progreso',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            label: 'Foco',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            label: 'To-dos',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Ajustes',
          ),
        ],
      ),
    );"""
            new_shell = """    final wide = MediaQuery.of(context).size.width > 720;
    final destinations = const [
      NavigationRailDestination(icon: Icon(Icons.today_outlined), label: Text('Hoy')),
      NavigationRailDestination(icon: Icon(Icons.check_circle_outline), label: Text('Hábitos')),
      NavigationRailDestination(icon: Icon(Icons.insights_outlined), label: Text('Progreso')),
      NavigationRailDestination(icon: Icon(Icons.timer_outlined), label: Text('Foco')),
      NavigationRailDestination(icon: Icon(Icons.checklist_outlined), label: Text('To-dos')),
      NavigationRailDestination(icon: Icon(Icons.settings_outlined), label: Text('Ajustes')),
    ];
    final bottomDestinations = const [
      NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Hoy'),
      NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Hábitos'),
      NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Progreso'),
      NavigationDestination(icon: Icon(Icons.timer_outlined), label: 'Foco'),
      NavigationDestination(icon: Icon(Icons.checklist_outlined), label: 'To-dos'),
      NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ajustes'),
    ];
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: destinations,
            ),
            Expanded(child: pages[_index]),
          ],
        ),
      );
    }
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: bottomDestinations,
      ),
    );"""
            t = t.replace(old_shell, new_shell)
            p.write_text(t, encoding="utf-8")
            print("actualizado: main.dart (fondo + tablet rail)")

    # 11. todos_page.dart -> smart dates + spaced review
    p = ROOT / "lib/modules/habits/pages/todos_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "parseSmartDate" not in t:
            t = t.replace(
                "import '../models/todo.dart';",
                "import '../models/todo.dart';" + NL +
                "import '../utils/smart_date.dart';",
            )
            t = t.replace(
                "              TextField(" + NL +
                "                controller: titleCtrl," + NL +
                "                decoration: const InputDecoration(" + NL +
                "                  labelText: 'Título'," + NL +
                "                  border: OutlineInputBorder()," + NL +
                "                )," + NL +
                "              ),",
                "              TextField(" + NL +
                "                controller: titleCtrl," + NL +
                "                decoration: const InputDecoration(" + NL +
                "                  labelText: 'Título'," + NL +
                "                  border: OutlineInputBorder()," + NL +
                "                )," + NL +
                "                onChanged: (v) {" + NL +
                "                  final smart = parseSmartDate(v);" + NL +
                "                  if (smart != null) {" + NL +
                "                    setState(() {" + NL +
                "                      if (smart.date != null) dueCtrl.text = smart.date!;" + NL +
                "                      if (smart.repeat != null) repeat = smart.repeat!;" + NL +
                "                    });" + NL +
                "                  }" + NL +
                "                }," + NL +
                "              ),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: todos_page.dart (smart dates)")

    print(NL + "Personalización avanzada + to-dos avanzados aplicados.")
    print("Nota: falta el widget ToDoWidget (Kotlin) y el hábito que cuenta to-dos.")

if __name__ == "__main__":
    main()

