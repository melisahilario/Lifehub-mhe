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
    # 1. streak_calculator.dart -> añadir chances
    w("lib/modules/habits/data/streak_calculator.dart", NL.join([
        "import '../models/habit_log.dart';",
        "",
        "class StreakStats {",
        "  const StreakStats({",
        "    required this.current,",
        "    required this.best,",
        "    required this.total,",
        "    required this.strength,",
        "    required this.chancesLeft,",
        "  });",
        "  final int current;",
        "  final int best;",
        "  final int total;",
        "  final double strength;",
        "  final int chancesLeft;",
        "}",
        "",
        "String dayKey(DateTime d) {",
        "  final m = d.month.toString().padLeft(2, '0');",
        "  final day = d.day.toString().padLeft(2, '0');",
        "  return '${d.year}-$m-$day';",
        "}",
        "",
        "StreakStats computeStats(",
        "  List<HabitLog> logs, {",
        "  DateTime? now,",
        "  DateTime? createdAt,",
        "  bool secondChances = true,",
        "}) {",
        "  final today = now ?? DateTime.now();",
        "  final dates = logs.map((l) => l.date).toSet();",
        "  final total = dates.length;",
        "",
        "  var current = 0;",
        "  var cursor = DateTime(today.year, today.month, today.day);",
        "  while (dates.contains(dayKey(cursor))) {",
        "    current++;",
        "    cursor = cursor.subtract(const Duration(days: 1));",
        "  }",
        "",
        "  final sorted = dates.toList()..sort();",
        "  var best = 0;",
        "  var run = 0;",
        "  DateTime? prev;",
        "  for (final s in sorted) {",
        "    final parts = s.split('-');",
        "    final d = DateTime(",
        "      int.parse(parts[0]),",
        "      int.parse(parts[1]),",
        "      int.parse(parts[2]),",
        "    );",
        "    if (prev != null && d.difference(prev).inDays == 1) {",
        "      run++;",
        "    } else {",
        "      run = 1;",
        "    }",
        "    if (run > best) best = run;",
        "    prev = d;",
        "  }",
        "",
        "  var count30 = 0;",
        "  for (var i = 0; i < 30; i++) {",
        "    final d = today.subtract(Duration(days: i));",
        "    if (dates.contains(dayKey(d))) count30++;",
        "  }",
        "  final strength = count30 / 30.0;",
        "",
        "  var chancesLeft = 0;",
        "  if (secondChances) {",
        "    final start = createdAt ?? today;",
        "    var bank = 0;",
        "    var day = DateTime(start.year, start.month, start.day);",
        "    while (!day.isAfter(today)) {",
        "      if (dates.contains(dayKey(day))) {",
        "        if (bank < 3 && day.difference(start).inDays % 30 == 0 &&",
        "            day.difference(start).inDays > 0) {",
        "          bank++;",
        "        }",
        "      }",
        "      day = day.add(const Duration(days: 1));",
        "    }",
        "    chancesLeft = bank;",
        "  }",
        "",
        "  return StreakStats(",
        "    current: current,",
        "    best: best,",
        "    total: total,",
        "    strength: strength,",
        "    chancesLeft: chancesLeft,",
        "  );",
        "}",
        "",
    ]))

    # 2. habit_card.dart -> mostrar chances
    p = ROOT / "lib/modules/habits/widgets/habit_card.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "chancesLeft" not in t:
            t = t.replace(
                "    required this.currentStreak,",
                "    required this.currentStreak," + NL + "    this.chancesLeft = 0,",
            )
            t = t.replace(
                "  final int currentStreak;",
                "  final int currentStreak;" + NL + "  final int chancesLeft;",
            )
            t = t.replace(
                "  String _subtitle() {",
                "  String _subtitle() {" + NL +
                "    final parts = <String>[];" + NL +
                "    if (chancesLeft > 0) {" + NL +
                "      parts.add('$chancesLeft ${chancesLeft == 1 ? 'chance' : 'chances'}');" + NL +
                "    }",
            )
            # quitar el parts duplicado que ya existía
            t = t.replace(
                "    final parts = <String>[];" + NL +
                "    final parts = <String>[];",
                "    final parts = <String>[];",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_card.dart (chances)")
        else:
            print("sin cambios: habit_card.dart")

    # 3. habits_page.dart -> pasar chancesLeft
    p = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "chancesLeft: stats.chancesLeft" not in t:
            t = t.replace(
                "                  currentStreak: stats.current,",
                "                  currentStreak: stats.current," + NL +
                "                  chancesLeft: stats.chancesLeft,",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (chances)")
        else:
            print("sin cambios: habits_page.dart")

    # 4. today_page.dart -> pasar chancesLeft
    p = ROOT / "lib/modules/habits/pages/today_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "chancesLeft: stats.chancesLeft" not in t:
            t = t.replace(
                "      currentStreak: stats.current,",
                "      currentStreak: stats.current," + NL +
                "      chancesLeft: stats.chancesLeft,",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: today_page.dart (chances)")
        else:
            print("sin cambios: today_page.dart")

    print(NL + "Rachas con chances aplicadas.")

if __name__ == "__main__":
    main()
