#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. Añadir uiLocalNotificationDateInterpretation a reminder_service.dart
    svc = ROOT / "lib/modules/habits/services/reminder_service.dart"
    if svc.exists():
        t = svc.read_text(encoding="utf-8")
        if "uiLocalNotificationDateInterpretation" not in t:
            t = t.replace(
                "      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,",
                "      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle," + NL +
                "      uiLocalNotificationDateInterpretation:" + NL +
                "          UILocalNotificationDateInterpretation.absoluteTime,",
            )
            svc.write_text(t, encoding="utf-8")
            print("actualizado: reminder_service.dart")
        else:
            print("sin cambios: reminder_service.dart")
    else:
        print("ERROR: no existe reminder_service.dart")

    # 2. Asegurar ndkVersion en build.gradle.kts
    gradle = ROOT / "android/app/build.gradle.kts"
    if gradle.exists():
        t = gradle.read_text(encoding="utf-8")
        if 'ndkVersion = "27.0.12077973"' not in t:
            if "ndkVersion" in t:
                import re
                t = re.sub(
                    r'ndkVersion\s*=\s*"[^"]*"',
                    'ndkVersion = "27.0.12077973"',
                    t,
                )
            else:
                t = t.replace(
                    "android {",
                    'android {' + NL + '    ndkVersion = "27.0.12077973"',
                    1,
                )
            gradle.write_text(t, encoding="utf-8")
            print("actualizado: build.gradle.kts (ndkVersion)")
        else:
            print("sin cambios: build.gradle.kts")
    else:
        print("ERROR: no existe build.gradle.kts")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix zonedSchedule y NDK' && git push")

if __name__ == "__main__":
    main()

