#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. app_database.dart -> tabla focus_sessions + version 7
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "focus_sessions" not in t:
            t = t.replace("version: 6,", "version: 7,")
            # Añadir creación de tabla en onCreate (antes del cierre del onCreate)
            old_oncreate_end = (
                "        await db.execute('''" + NL +
                "          CREATE TABLE settings (" + NL +
                "            key TEXT PRIMARY KEY," + NL +
                "            value TEXT NOT NULL" + NL +
                "          )" + NL +
                "        ''');" + NL +
                "      },"
            )
            new_oncreate_end = (
                "        await db.execute('''" + NL +
                "          CREATE TABLE settings (" + NL +
                "            key TEXT PRIMARY KEY," + NL +
                "            value TEXT NOT NULL" + NL +
                "          )" + NL +
                "        ''');" + NL +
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
            if old_oncreate_end in t:
                t = t.replace(old_oncreate_end, new_oncreate_end)
            # Añadir migración
            if "oldVersion < 7" not in t:
                t = t.replace(
                    "        if (oldVersion < 6) {" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN keepReminding INTEGER NOT NULL DEFAULT 0');" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN reminderWeekdays TEXT NOT NULL DEFAULT '[]'\");" + NL +
                    "        }",
                    "        if (oldVersion < 6) {" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN keepReminding INTEGER NOT NULL DEFAULT 0');" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN reminderWeekdays TEXT NOT NULL DEFAULT '[]'\");" + NL +
                    "        }" + NL +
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
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (tabla focus_sessions + version 7)")
        else:
            print("sin cambios: app_database.dart")

    # 2. focus_page.dart -> reemplazar _HabitLogHelper por HabitLog real
    p = ROOT / "lib/modules/habits/pages/focus_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        # Añadir import de HabitLog
        if "models/habit_log.dart" not in t:
            t = t.replace(
                "import '../models/focus_session.dart';",
                "import '../models/focus_session.dart';" + NL +
                "import '../models/habit_log.dart';",
            )
        # Reemplazar la llamada _makeLog por HabitLog directo
        old_make = """      final existing = await repo.logFor(_habitId!, today);
      await repo.upsertLog(_makeLog(_habitId!, today, existing?.count ?? 0));"""
        new_make = """      final existing = await repo.logFor(_habitId!, today);
      await repo.upsertLog(HabitLog(
        habitId: _habitId!,
        date: today,
        count: (existing?.count ?? 0) + 1,
      ));"""
        t = t.replace(old_make, new_make)
        # Eliminar el método _makeLog y la clase helper
        t = t.replace(
            "  dynamic _makeLog(String habitId, String date, double count) {" + NL +
            "    // import dinámico para evitar ciclo" + NL +
            "    return _HabitLogHelper(habitId: habitId, date: date, count: count + 1).build();" + NL +
            "  }" + NL + NL,
            "",
        )
        t = t.replace(
            NL + "// Helper para no importar HabitLog aquí y evitar dependencias circulares." + NL +
            "class _HabitLogHelper {" + NL +
            "  _HabitLogHelper({" + NL +
            "    required this.habitId," + NL +
            "    required this.date," + NL +
            "    required this.count," + NL +
            "  });" + NL +
            "  final String habitId;" + NL +
            "  final String date;" + NL +
            "  final double count;" + NL +
            "  dynamic build() => throw UnimplementedError('se reemplaza en runtime');" + NL +
            "}" + NL,
            "",
        )
        p.write_text(t, encoding="utf-8")
        print("actualizado: focus_page.dart (HabitLog real, sin helper)")

    # 3. main.dart -> añadir pestaña Foco
    p = ROOT / "lib/main.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "FocusPage" not in t:
            t = t.replace(
                "import 'modules/habits/pages/settings_page.dart';",
                "import 'modules/habits/pages/settings_page.dart';" + NL +
                "import 'modules/habits/pages/focus_page.dart';",
            )
            t = t.replace(
                "      ProgressPage()," + NL +
                "      SettingsPage(),",
                "      ProgressPage()," + NL +
                "      FocusPage()," + NL +
                "      SettingsPage(),",
            )
            t = t.replace(
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.insights_outlined)," + NL +
                "            label: 'Progreso'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.settings_outlined)," + NL +
                "            label: 'Ajustes'," + NL +
                "          ),",
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.insights_outlined)," + NL +
                "            label: 'Progreso'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.timer_outlined)," + NL +
                "            label: 'Foco'," + NL +
                "          )," + NL +
                "          NavigationDestination(" + NL +
                "            icon: Icon(Icons.settings_outlined)," + NL +
                "            label: 'Ajustes'," + NL +
                "          ),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: main.dart (pestaña Foco)")
        else:
            print("sin cambios: main.dart")

    print(NL + "Bloque Foco completado. Ahora: flutter pub get && git add . && git commit -m 'Foco completo: tabla + pestaña + helper' && git push")

if __name__ == "__main__":
    main()
