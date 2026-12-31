#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")

def main():
    p = ROOT / "lib/modules/habits/services/reminder_service.dart"
    if not p.exists():
        print("ERROR: no existe reminder_service.dart")
        return
    t = p.read_text(encoding="utf-8")
    if "requestExactAlarmPermission()" in t:
        t = t.replace(
            "requestExactAlarmPermission()",
            "requestExactAlarmsPermission()",
        )
        p.write_text(t, encoding="utf-8")
        print("actualizado: reminder_service.dart (requestExactAlarmsPermission)")
    elif "requestExactAlarmsPermission()" in t:
        print("sin cambios: ya usa requestExactAlarmsPermission")
    else:
        print("No se encontró la llamada a requestExactAlarmPermission")
    print("\nListo. Ahora: git add . && git commit -m 'Fix requestExactAlarmsPermission' && git push")

if __name__ == "__main__":
    main()
