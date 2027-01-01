#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 3. habit_form_page.dart
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "keepReminding" not in t:
            t = t.replace(
                "  int? _reminderHour;",
                "  int? _reminderHour;" + NL +
                "  bool _keepReminding = false;" + NL +
                "  final Set<int> _reminderWeekdays = {};",
            )
            t = t.replace(
                "      _reminderMinute = h.reminderMinute;",
                "      _reminderMinute = h.reminderMinute;" + NL +
                "      _keepReminding = h.keepReminding;" + NL +
                "      _reminderWeekdays.addAll(h.reminderWeekdays);",
            )
            t = t.replace(
                "        reminderMinute: _reminderMinute,",
                "        reminderMinute: _reminderMinute," + NL +
                "        keepReminding: _keepReminding," + NL +
                "        reminderWeekdays: _reminderWeekdays.toList()..sort(),",
            )
            # UI: keepReminding + días de recordatorio, antes de Vacaciones
            old_ui = (
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Vacaciones', style: TextStyle(fontWeight: FontWeight.w700)),"
            )
            new_ui = (
                "            const SizedBox(height: 8)," + NL +
                "            SwitchListTile(" + NL +
                "              title: const Text('Seguir recordando aunque esté hecho')," + NL +
                "              value: _keepReminding," + NL +
                "              onChanged: (v) => setState(() => _keepReminding = v)," + NL +
                "            )," + NL +
                "            if (_reminderHour != null) ...[" + NL +
                "              const SizedBox(height: 8)," + NL +
                "              const Text('Días del recordatorio', style: TextStyle(fontWeight: FontWeight.w600))," + NL +
                "              const SizedBox(height: 4)," + NL +
                "              Wrap(" + NL +
                "                spacing: 6," + NL +
                "                children: [" + NL +
                "                  for (var d = 1; d <= 7; d++)" + NL +
                "                    FilterChip(" + NL +
                "                      label: Text(_weekdayLabel(d))," + NL +
                "                      selected: _reminderWeekdays.contains(d)," + NL +
                "                      onSelected: (sel) => setState(() {" + NL +
                "                        if (sel) {" + NL +
                "                          _reminderWeekdays.add(d);" + NL +
                "                        } else {" + NL +
                "                          _reminderWeekdays.remove(d);" + NL +
                "                        }" + NL +
                "                      })," + NL +
                "                    )," + NL +
                "                ]," + NL +
                "              )," + NL +
                "            ]," + NL +
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Vacaciones', style: TextStyle(fontWeight: FontWeight.w700)),"
            )
            t = t.replace(old_ui, new_ui)

            old_sched = (
                "      if (h.hasReminder) {" + NL +
                "        await ReminderService.instance.scheduleDaily(" + NL +
                "          id: id.hashCode," + NL +
                "          title: 'LifeHub'," + NL +
                "          body: 'Es hora de: $name'," + NL +
                "          hour: h.reminderHour!," + NL +
                "          minute: h.reminderMinute!," + NL +
                "        );" + NL +
                "      } else {" + NL +
                "        await ReminderService.instance.cancel(id.hashCode);" + NL +
                "      }"
            )
            new_sched = (
                "      if (h.hasReminder) {" + NL +
                "        if (h.reminderWeekdays.isEmpty) {" + NL +
                "          await ReminderService.instance.scheduleDaily(" + NL +
                "            id: id.hashCode," + NL +
                "            title: 'LifeHub'," + NL +
                "            body: 'Es hora de: $name'," + NL +
                "            hour: h.reminderHour!," + NL +
                "            minute: h.reminderMinute!," + NL +
                "            payload: '$id|done'," + NL +
                "          );" + NL +
                "        } else {" + NL +
                "          for (final wd in h.reminderWeekdays) {" + NL +
                "            await ReminderService.instance.scheduleWeekly(" + NL +
                "              id: id.hashCode + wd," + NL +
                "              title: 'LifeHub'," + NL +
                "              body: 'Es hora de: $name'," + NL +
                "              weekday: wd," + NL +
                "              hour: h.reminderHour!," + NL +
                "              minute: h.reminderMinute!," + NL +
                "              payload: '$id|done'," + NL +
                "            );" + NL +
                "          }" + NL +
                "        }" + NL +
                "      } else {" + NL +
                "        await ReminderService.instance.cancel(id.hashCode);" + NL +
                "      }"
            )
            t = t.replace(old_sched, new_sched)
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_form_page.dart")

    # 4. habit.dart
    p = ROOT / "lib/modules/habits/models/habit.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "keepReminding" not in t:
            t = t.replace(
                "    this.reminderMinute,",
                "    this.reminderMinute," + NL +
                "    this.keepReminding = false," + NL +
                "    this.reminderWeekdays = const [],",
            )
            t = t.replace(
                "  final int? reminderMinute;",
                "  final int? reminderMinute;" + NL +
                "  final bool keepReminding;" + NL +
                "  final List<int> reminderWeekdays;",
            )
            t = t.replace(
                "    'reminderMinute': reminderMinute,",
                "    'reminderMinute': reminderMinute," + NL +
                "    'keepReminding': keepReminding," + NL +
                "    'reminderWeekdays': reminderWeekdays.toString(),",
            )
            t = t.replace(
                "    reminderMinute: (m['reminderMinute'] as num?)?.toInt(),",
                "    reminderMinute: (m['reminderMinute'] as num?)?.toInt()," + NL +
                "    keepReminding: m['keepReminding'] == true," + NL +
                "    reminderWeekdays: _parseIntList(m['reminderWeekdays']),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit.dart")

    # 5. app_database.dart
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "keepReminding" not in t:
            t = t.replace(
                "            reminderMinute INTEGER,",
                "            reminderMinute INTEGER," + NL +
                "            keepReminding INTEGER NOT NULL DEFAULT 0," + NL +
                "            reminderWeekdays TEXT NOT NULL DEFAULT '[]',",
            )
            t = t.replace("version: 5,", "version: 6,")
            if "oldVersion < 6" not in t:
                t = t.replace(
                    "        if (oldVersion < 5) {" + NL +
                    "          await db.execute(\"ALTER TABLE habit_logs ADD COLUMN note TEXT NOT NULL DEFAULT ''\");" + NL +
                    "        }",
                    "        if (oldVersion < 5) {" + NL +
                    "          await db.execute(\"ALTER TABLE habit_logs ADD COLUMN note TEXT NOT NULL DEFAULT ''\");" + NL +
                    "        }" + NL +
                    "        if (oldVersion < 6) {" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN keepReminding INTEGER NOT NULL DEFAULT 0');" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN reminderWeekdays TEXT NOT NULL DEFAULT '[]'\");" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart")

    # 6. main.dart
    p = ROOT / "lib/main.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "ReminderActions" not in t:
            t = t.replace(
                "import 'modules/habits/services/reminder_service.dart';",
                "import 'modules/habits/services/reminder_service.dart';" + NL +
                "import 'modules/habits/services/reminder_actions.dart';",
            )
            t = t.replace(
                "  await ReminderService.instance.init();",
                "  await ReminderService.instance.init();" + NL +
                "  ReminderActions.instance.register();",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: main.dart")

    print(NL + "Pasos 3-6 aplicados. Ahora: flutter pub get && git add . && git commit -m 'Recordatorios acciones (fix)' && git push")

if __name__ == "__main__":
    main()
