#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. habit.dart -> pastGoals, missReasons, fromLastDone
    p = ROOT / "lib/modules/habits/models/habit.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "fromLastDone" not in t:
            t = t.replace(
                "    this.iconIsImage = false,",
                "    this.iconIsImage = false," + NL +
                "    this.pastGoals = const {}," + NL +
                "    this.missReasons = const {}," + NL +
                "    this.fromLastDone = false,",
            )
            t = t.replace(
                "  final bool iconIsImage;",
                "  final bool iconIsImage;" + NL +
                "  final Map<String, double> pastGoals;" + NL +
                "  final Map<String, String> missReasons;" + NL +
                "  final bool fromLastDone;",
            )
            t = t.replace(
                "    'iconIsImage': iconIsImage,",
                "    'iconIsImage': iconIsImage," + NL +
                "    'pastGoals': pastGoals.toString()," + NL +
                "    'missReasons': missReasons.toString()," + NL +
                "    'fromLastDone': fromLastDone,",
            )
            t = t.replace(
                "    iconIsImage: m['iconIsImage'] == true,",
                "    iconIsImage: m['iconIsImage'] == true," + NL +
                "    pastGoals: _parseDoubleMap(m['pastGoals'])," + NL +
                "    missReasons: _parseStringMap(m['missReasons'])," + NL +
                "    fromLastDone: m['fromLastDone'] == true,",
            )
            t = t.replace(
                "  static List<String> _parseStringList(Object? v) {",
                "  static Map<String, double> _parseDoubleMap(Object? v) {" + NL +
                "    if (v == null) return const {};" + NL +
                "    final s = v.toString().replaceAll('{', '').replaceAll('}', '');" + NL +
                "    if (s.trim().isEmpty) return const {};" + NL +
                "    final out = <String, double>{};" + NL +
                "    for (final e in s.split(',')) {" + NL +
                "      final p = e.split(':');" + NL +
                "      if (p.length == 2) {" + NL +
                "        final d = double.tryParse(p[1].trim());" + NL +
                "        if (d != null) out[p[0].trim()] = d;" + NL +
                "      }" + NL +
                "    }" + NL +
                "    return out;" + NL +
                "  }" + NL + NL +
                "  static Map<String, String> _parseStringMap(Object? v) {" + NL +
                "    if (v == null) return const {};" + NL +
                "    final s = v.toString().replaceAll('{', '').replaceAll('}', '');" + NL +
                "    if (s.trim().isEmpty) return const {};" + NL +
                "    final out = <String, String>{};" + NL +
                "    for (final e in s.split(',')) {" + NL +
                "      final p = e.split(':');" + NL +
                "      if (p.length == 2) out[p[0].trim()] = p[1].trim();" + NL +
                "    }" + NL +
                "    return out;" + NL +
                "  }" + NL + NL +
                "  static List<String> _parseStringList(Object? v) {",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit.dart (pastGoals, missReasons, fromLastDone)")

    # 2. app_database.dart -> columnas + version 12
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "pastGoals" not in t:
            t = t.replace(
                "            iconIsImage INTEGER NOT NULL DEFAULT 0,",
                "            iconIsImage INTEGER NOT NULL DEFAULT 0," + NL +
                "            pastGoals TEXT NOT NULL DEFAULT '{}'," + NL +
                "            missReasons TEXT NOT NULL DEFAULT '{}'," + NL +
                "            fromLastDone INTEGER NOT NULL DEFAULT 0,",
            )
            t = t.replace("version: 11,", "version: 12,")
            if "oldVersion < 12" not in t:
                t = t.replace(
                    "        if (oldVersion < 11) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN coverPath TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN customIcon TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN iconIsImage INTEGER NOT NULL DEFAULT 0');" + NL +
                    "        }",
                    "        if (oldVersion < 11) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN coverPath TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN customIcon TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN iconIsImage INTEGER NOT NULL DEFAULT 0');" + NL +
                    "        }" + NL +
                    "        if (oldVersion < 12) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN pastGoals TEXT NOT NULL DEFAULT '{}'\");" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN missReasons TEXT NOT NULL DEFAULT '{}'\");" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN fromLastDone INTEGER NOT NULL DEFAULT 0');" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (version 12)")

    # 3. habits_page.dart -> hábito que cuenta to-dos
    p = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todoLink" in t and "countTodos" not in t:
            t = t.replace(
                "    final allLogs = ref.watch(allLogsProvider);",
                "    final allLogs = ref.watch(allLogsProvider);" + NL +
                "    final todosAsync = ref.watch(todosProvider);",
            )
            t = t.replace(
                "    final style = ref.watch(styleProvider);",
                "    final style = ref.watch(styleProvider);" + NL +
                "    final todos = todosAsync.asData?.value ?? const [];",
            )
            t = t.replace(
                "              final doneToday = todayLog != null;",
                "              var doneToday = todayLog != null;" + NL +
                "              if (h.todoLink.isNotEmpty) {" + NL +
                "                final projectTodos = todos.where((t) => t.project == h.todoLink).toList();" + NL +
                "                if (projectTodos.isNotEmpty) {" + NL +
                "                  doneToday = projectTodos.every((t) => t.done);" + NL +
                "                }" + NL +
                "              }",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (hábito que cuenta to-dos)")

    # 4. todo_provider.dart -> import en habits_page
    p = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "todo_provider.dart" not in t:
            t = t.replace(
                "import '../providers/style_provider.dart';",
                "import '../providers/style_provider.dart';" + NL +
                "import '../providers/todo_provider.dart';",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (import todo_provider)")

    # 5. habit_form_page.dart -> fromLastDone + missReasons
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "_fromLastDone" not in t:
            t = t.replace(
                "  bool _iconIsImage = false;",
                "  bool _iconIsImage = false;" + NL +
                "  bool _fromLastDone = false;",
            )
            t = t.replace(
                "      _iconIsImage = h.iconIsImage;",
                "      _iconIsImage = h.iconIsImage;" + NL +
                "      _fromLastDone = h.fromLastDone;",
            )
            t = t.replace(
                "        iconIsImage: _iconIsImage,",
                "        iconIsImage: _iconIsImage," + NL +
                "        fromLastDone: _fromLastDone,",
            )
            t = t.replace(
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Portada (ruta de imagen)',",
                "            if (_interval == 4) ...[" + NL +
                "              const SizedBox(height: 8)," + NL +
                "              SwitchListTile(" + NL +
                "                title: const Text('Contar desde el último hecho')," + NL +
                "                value: _fromLastDone," + NL +
                "                onChanged: (v) => setState(() => _fromLastDone = v)," + NL +
                "              )," + NL +
                "            ]," + NL +
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Portada (ruta de imagen)',",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_form_page.dart (fromLastDone)")

    print(NL + "Script 2 (Lógica avanzada) aplicado. Ejecuta y compila antes del script 3.")

if __name__ == "__main__":
    main()

