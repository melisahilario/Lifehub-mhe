#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. pubspec.yaml -> añadir permission_handler
    pub = ROOT / "pubspec.yaml"
    if pub.exists():
        t = pub.read_text(encoding="utf-8")
        if "permission_handler:" not in t:
            t = t.replace(
                "  flutter_timezone: ^4.0.1",
                "  flutter_timezone: ^4.0.1" + NL + "  permission_handler: ^11.3.1",
            )
            pub.write_text(t, encoding="utf-8")
            print("actualizado: pubspec.yaml (permission_handler)")

    # 2. reminder_service.dart -> pedir permisos y usar alarma inexacta
    svc = ROOT / "lib/modules/habits/services/reminder_service.dart"
    if svc.exists():
        t = svc.read_text(encoding="utf-8")
        if "permission_handler" not in t:
            t = t.replace(
                "import 'package:flutter_timezone/flutter_timezone.dart';",
                "import 'package:flutter_timezone/flutter_timezone.dart';" + NL +
                "import 'package:permission_handler/permission_handler.dart';" + NL +
                "import 'dart:io' show Platform;",
            )
        # Pedir permisos tras initialize
        if "Permission.notification" not in t:
            t = t.replace(
                "    _ready = true;",
                "    _ready = true;" + NL +
                "    if (Platform.isAndroid) {" + NL +
                "      if (await Permission.notification.isDenied) {" + NL +
                "        await Permission.notification.request();" + NL +
                "      }" + NL +
                "      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<" + NL +
                "          AndroidFlutterLocalNotificationsPlugin>();" + NL +
                "      await androidPlugin?.requestExactAlarmPermission();" + NL +
                "    }",
            )
        # Cambiar a inexactAllowWhileIdle (más fiable sin permiso exacto)
        t = t.replace(
            "androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,",
            "androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,",
        )
        svc.write_text(t, encoding="utf-8")
        print("actualizado: reminder_service.dart (permisos + alarma inexacta)")

    # 3. AndroidManifest.xml -> añadir permisos
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        t = manifest.read_text(encoding="utf-8")
        needed = [
            '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
            '<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />',
            '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />',
        ]
        added = False
        for perm in needed:
            if perm not in t:
                t = t.replace("<application", perm + NL + "    <application", 1)
                added = True
        if added:
            manifest.write_text(t, encoding="utf-8")
            print("actualizado: AndroidManifest.xml (permisos)")

    # 4. habits_page.dart -> invalidar tras cerrar el formulario
    hp = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if hp.exists():
        t = hp.read_text(encoding="utf-8")
        t = t.replace(
            "                  onOpen: () {" + NL +
            "                    Navigator.of(context).push(" + NL +
            "                      MaterialPageRoute(" + NL +
            "                        builder: (_) => HabitFormPage(existing: h)," + NL +
            "                      )," + NL +
            "                    );" + NL +
            "                  },",
            "                  onOpen: () async {" + NL +
            "                    await Navigator.of(context).push(" + NL +
            "                      MaterialPageRoute(" + NL +
            "                        builder: (_) => HabitFormPage(existing: h)," + NL +
            "                      )," + NL +
            "                    );" + NL +
            "                    ref.invalidate(habitsProvider);" + NL +
            "                    ref.invalidate(allLogsProvider);" + NL +
            "                  },",
        )
        t = t.replace(
            "        onPressed: () {" + NL +
            "          Navigator.of(context).push(" + NL +
            "            MaterialPageRoute(" + NL +
            "              builder: (_) => const HabitFormPage()," + NL +
            "            )," + NL +
            "          );" + NL +
            "        },",
            "        onPressed: () async {" + NL +
            "          await Navigator.of(context).push(" + NL +
            "            MaterialPageRoute(" + NL +
            "              builder: (_) => const HabitFormPage()," + NL +
            "            )," + NL +
            "          );" + NL +
            "          ref.invalidate(habitsProvider);" + NL +
            "          ref.invalidate(allLogsProvider);" + NL +
            "        },",
        )
        hp.write_text(t, encoding="utf-8")
        print("actualizado: habits_page.dart (invalidar tras pop)")

    # 5. today_page.dart -> igual
    tp = ROOT / "lib/modules/habits/pages/today_page.dart"
    if tp.exists():
        t = tp.read_text(encoding="utf-8")
        t = t.replace(
            "      onOpen: () {" + NL +
            "        Navigator.of(context).push(" + NL +
            "          MaterialPageRoute(" + NL +
            "            builder: (_) => HabitFormPage(existing: habit)," + NL +
            "          )," + NL +
            "        );" + NL +
            "      },",
            "      onOpen: () async {" + NL +
            "        await Navigator.of(context).push(" + NL +
            "          MaterialPageRoute(" + NL +
            "            builder: (_) => HabitFormPage(existing: habit)," + NL +
            "          )," + NL +
            "        );" + NL +
            "        ref.invalidate(habitsProvider);" + NL +
            "        ref.invalidate(allLogsProvider);" + NL +
            "      },",
        )
        t = t.replace(
            "        onPressed: () {" + NL +
            "          Navigator.of(context).push(" + NL +
            "            MaterialPageRoute(" + NL +
            "              builder: (_) => const HabitFormPage()," + NL +
            "            )," + NL +
            "          );" + NL +
            "        },",
            "        onPressed: () async {" + NL +
            "          await Navigator.of(context).push(" + NL +
            "            MaterialPageRoute(" + NL +
            "              builder: (_) => const HabitFormPage()," + NL +
            "            )," + NL +
            "          );" + NL +
            "          ref.invalidate(habitsProvider);" + NL +
            "          ref.invalidate(allLogsProvider);" + NL +
            "        },",
        )
        tp.write_text(t, encoding="utf-8")
        print("actualizado: today_page.dart (invalidar tras pop)")

    print(NL + "Listo. Ahora: flutter pub get && git add . && git commit -m 'Fix refresco UI y permisos notificaciones' && git push")

if __name__ == "__main__":
    main()
