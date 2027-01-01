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
    # 1. reminder_service.dart -> acciones + schedule por días
    w("lib/modules/habits/services/reminder_service.dart", NL.join([
        "import 'dart:io' show Platform;",
        "import 'package:flutter_local_notifications/flutter_local_notifications.dart';",
        "import 'package:timezone/data/latest_all.dart' as tz;",
        "import 'package:timezone/timezone.dart' as tz;",
        "import 'package:flutter_timezone/flutter_timezone.dart';",
        "import 'package:permission_handler/permission_handler.dart';",
        "",
        "class ReminderService {",
        "  ReminderService._();",
        "  static final ReminderService instance = ReminderService._();",
        "  final _plugin = FlutterLocalNotificationsPlugin();",
        "  bool _ready = false;",
        "",
        "  Future<void> init() async {",
        "    if (_ready) return;",
        "    tz.initializeTimeZones();",
        "    try {",
        "      final name = await FlutterTimezone.getLocalTimezone();",
        "      tz.setLocalLocation(tz.getLocation(name));",
        "    } catch (_) {",
        "      tz.setLocalLocation(tz.getLocation('UTC'));",
        "    }",
        "    const android = AndroidInitializationSettings('@mipmap/ic_launcher');",
        "    const ios = DarwinInitializationSettings();",
        "    await _plugin.initialize(",
        "      const InitializationSettings(android: android, iOS: ios),",
        "      onDidReceiveNotificationResponse: (response) {",
        "        // Acciones: done / snooze / add",
        "        // El payload es 'habitId|action'",
        "        final payload = response.payload ?? '';",
        "        if (payload.isEmpty) return;",
        "        final parts = payload.split('|');",
        "        if (parts.length < 2) return;",
        "        final habitId = parts[0];",
        "        final action = parts[1];",
        "        // Se delega en el callback registrado por la app",
        "        _onAction?.call(habitId, action);",
        "      },",
        "    );",
        "    _ready = true;",
        "    if (Platform.isAndroid) {",
        "      if (await Permission.notification.isDenied) {",
        "        await Permission.notification.request();",
        "      }",
        "      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<",
        "          AndroidFlutterLocalNotificationsPlugin>();",
        "      await androidPlugin?.requestExactAlarmsPermission();",
        "    }",
        "  }",
        "",
        "  void Function(String habitId, String action)? _onAction;",
        "",
        "  void setActionHandler(void Function(String habitId, String action) handler) {",
        "    _onAction = handler;",
        "  }",
        "",
        "  Future<void> scheduleDaily({",
        "    required int id,",
        "    required String title,",
        "    required String body,",
        "    required int hour,",
        "    required int minute,",
        "    String? payload,",
        "  }) async {",
        "    await init();",
        "    final now = tz.TZDateTime.now(tz.local);",
        "    var when = tz.TZDateTime(",
        "      tz.local, now.year, now.month, now.day, hour, minute,",
        "    );",
        "    if (when.isBefore(now)) {",
        "      when = when.add(const Duration(days: 1));",
        "    }",
        "    await _plugin.zonedSchedule(",
        "      id,",
        "      title,",
        "      body,",
        "      when,",
        "      _details(payload),",
        "      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,",
        "      uiLocalNotificationDateInterpretation:",
        "          UILocalNotificationDateInterpretation.absoluteTime,",
        "      matchDateTimeComponents: DateTimeComponents.time,",
        "    );",
        "  }",
        "",
        "  Future<void> scheduleWeekly({",
        "    required int id,",
        "    required String title,",
        "    required String body,",
        "    required int weekday,",
        "    required int hour,",
        "    required int minute,",
        "    String? payload,",
        "  }) async {",
        "    await init();",
        "    final now = tz.TZDateTime.now(tz.local);",
        "    var when = tz.TZDateTime(",
        "      tz.local, now.year, now.month, now.day, hour, minute,",
        "    );",
        "    while (when.weekday != weekday || when.isBefore(now)) {",
        "      when = when.add(const Duration(days: 1));",
        "    }",
        "    await _plugin.zonedSchedule(",
        "      id,",
        "      title,",
        "      body,",
        "      when,",
        "      _details(payload),",
        "      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,",
        "      uiLocalNotificationDateInterpretation:",
        "          UILocalNotificationDateInterpretation.absoluteTime,",
        "      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,",
        "    );",
        "  }",
        "",
        "  NotificationDetails _details(String? payload) {",
        "    return NotificationDetails(",
        "      android: AndroidNotificationDetails(",
        "        'habits',",
        "        'Hábitos',",
        "        channelDescription: 'Recordatorios de hábitos',",
        "        importance: Importance.high,",
        "        priority: Priority.high,",
        "        actions: const [",
        "          AndroidNotificationAction('done', 'Hecho', showsUserInterface: false),",
        "          AndroidNotificationAction('snooze', 'Posponer 5 min', showsUserInterface: false),",
        "          AndroidNotificationAction('add', 'Añadir +1', showsUserInterface: false),",
        "        ],",
        "      ),",
        "      iOS: const DarwinNotificationDetails(),",
        "    );",
        "  }",
        "",
        "  Future<void> cancel(int id) async {",
        "    await init();",
        "    await _plugin.cancel(id);",
        "  }",
        "}",
        "",
    ]))

    # 2. reminder_actions.dart -> handler de acciones (actualiza BD)
    w("lib/modules/habits/services/reminder_actions.dart", NL.join([
        "import '../data/habit_repository.dart';",
        "import '../models/habit_log.dart';",
        "import '../services/reminder_service.dart';",
        "",
        "class ReminderActions {",
        "  ReminderActions._();",
        "  static final ReminderActions instance = ReminderActions._();",
        "",
        "  void register() {",
        "    ReminderService.instance.setActionHandler(_handle);",
        "  }",
        "",
        "  Future<void> _handle(String habitId, String action) async {",
        "    final repo = HabitRepository();",
        "    final now = DateTime.now();",
        "    final key = _dayKey(now);",
        "    final existing = await repo.logFor(habitId, key);",
        "    switch (action) {",
        "      case 'done':",
        "        await repo.upsertLog(HabitLog(",
        "          habitId: habitId,",
        "          date: key,",
        "          count: existing?.count ?? 1,",
        "          hour: now.hour,",
        "          minute: now.minute,",
        "        ));",
        "        break;",
        "      case 'snooze':",
        "        // Reprogamar en 5 minutos (simple: una notificación nueva)",
        "        final later = now.add(const Duration(minutes: 5));",
        "        await ReminderService.instance.scheduleDaily(",
        "          id: (habitId.hashCode + 1000),",
        "          title: 'LifeHub',",
        "          body: 'Snooze: recuerda tu hábito',",
        "          hour: later.hour,",
        "          minute: later.minute,",
        "          payload: '$habitId|done',",
        "        );",
        "        break;",
        "      case 'add':",
        "        await repo.upsertLog(HabitLog(",
        "          habitId: habitId,",
        "          date: key,",
        "          count: (existing?.count ?? 0) + 1,",
        "        ));",
        "        break;",
        "    }",
        "  }",
        "",
        "  String _dayKey(DateTime d) {",
        "    final m = d.month.toString().padLeft(2, '0');",
        "    final day = d.day.toString().padLeft(2, '0');",
        "    return '${d.year}-$m-$day';",
        "  }",
        "}",
        "",
    ]))

    # 3. habit_form_page.dart -> recordatorio con días concretos + keep reminding
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        # Añadir campos keepReminding y reminderWeekdays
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
            # Añadir UI de keepReminding y días de recordatorio tras el row de recordatorio
            t = t.replace(
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Vacaciones', style: TextStyle(fontWeight: FontWeight.w700)),",
                "            const SizedBox(height: 8)," + NL +
                "            SwitchListTile(" + NL +
                "              title: const Text('Seguir recordando aunque esté hecho')," + NL +
                "              value: _keepReminding," + NL +
                "              onChanged: (v) => setState(() => _keepReminding = v)," + NL +
                "            )," + NL +
                "            if (_reminderHour != null) ...[",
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
                "            const Text('Vacaciones', style: TextStyle(fontWeight: FontWeight.w700)),",
            )
            # En _save, programar recordatorio según días
            old_sched = """      if (h.hasReminder) {
        await ReminderService.instance.scheduleDaily(
          id: id.hashCode,
          title: 'LifeHub',
          body: 'Es hora de: $name',
          hour: h.reminderHour!,
          minute: h.reminderMinute!,
        );
      } else {
        await ReminderService.instance.cancel(id.hashCode);
      }"""
            new_sched = """      if (h.hasReminder) {
        if (h.reminderWeekdays.isEmpty) {
          await ReminderService.instance.scheduleDaily(
            id: id.hashCode,
            title: 'LifeHub',
            body: 'Es hora de: $name',
            hour: h.reminderHour!,
            minute: h.reminderMinute!,
            payload: '$id|done',
          );
        } else {
          for (final wd in h.reminderWeekdays) {
            await ReminderService.instance.scheduleWeekly(
              id: id.hashCode + wd,
              title: 'LifeHub',
              body: 'Es hora de: $name',
              weekday: wd,
              hour: h.reminderHour!,
              minute: h.reminderMinute!,
              payload: '$id|done',
            );
          }
        }
      } else {
        await ReminderService.instance.cancel(id.hashCode);
      }"""
            t = t.replace(old_sched, new_sched)
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_form_page.dart (recordatorio con días + keep reminding)")

    # 4. habit.dart -> añadir keepReminding y reminderWeekdays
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
            print("actualizado: habit.dart (keepReminding + reminderWeekdays)")

    # 5. app_database.dart -> columnas keepReminding y reminderWeekdays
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
            print("actualizado: app_database.dart (keepReminding + reminderWeekdays)")

    # 6. main.dart -> registrar ReminderActions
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
            print("actualizado: main.dart (registrar ReminderActions)")

    print(NL + "Recordatorios con acciones + keep reminding + días concretos aplicados.")

if __name__ == "__main__":
    main()

