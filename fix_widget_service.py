#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    p = ROOT / "lib/modules/habits/services/widget_service.dart"
    if not p.exists():
        print("ERROR: no existe widget_service.dart")
        return

    content = NL.join([
        "import 'package:home_widget/home_widget.dart';",
        "import '../models/habit.dart';",
        "import '../models/habit_log.dart';",
        "import '../models/todo.dart';",
        "import '../data/streak_calculator.dart';",
        "",
        "class WidgetService {",
        "  WidgetService._();",
        "  static final WidgetService instance = WidgetService._();",
        "",
        "  static const _androidName = 'HabitWidget';",
        "  static const _androidTodoName = 'ToDoWidget';",
        "",
        "  Future<void> update(",
        "    List<Habit> habits,",
        "    Map<String, List<HabitLog>> logs,",
        "  ) async {",
        "    final today = dayKey(DateTime.now());",
        "    final lines = <String>[];",
        "    for (final h in habits) {",
        "      if (h.archivedAt != null) continue;",
        "      final hl = logs[h.id] ?? const <HabitLog>[];",
        "      final done = hl.any((l) => l.date == today);",
        "      final stats = computeStats(h, hl);",
        "      lines.add('${done ? '✓' : '○'} ${h.name} · ${stats.current}');",
        "    }",
        "    await HomeWidget.saveWidgetData<String>(",
        "      'habits_text',",
        "      lines.join('\\n'),",
        "    );",
        "    await HomeWidget.saveWidgetData<int>('habits_count', habits.length);",
        "    await HomeWidget.updateWidget(androidName: _androidName);",
        "  }",
        "",
        "  Future<void> updateTodos(List<Todo> todos) async {",
        "    final pending = todos.where((t) => !t.done).toList();",
        "    final lines = pending.map((t) => '○ ${t.title}').join('\\n');",
        "    await HomeWidget.saveWidgetData<String>(",
        "      'todos_text',",
        "      lines.isEmpty ? 'Sin tareas' : lines,",
        "    );",
        "    await HomeWidget.updateWidget(androidName: _androidTodoName);",
        "  }",
        "}",
        "",
    ])
    p.write_text(content, encoding="utf-8")
    print("sobrescrito: widget_service.dart (limpio)")
    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: widget_service limpio' && git push")

if __name__ == "__main__":
    main()

