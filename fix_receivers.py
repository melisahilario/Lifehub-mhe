#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. Corregir requestExactAlarmPermission -> requestExactAlarmsPermission
    svc = ROOT / "lib/modules/habits/services/reminder_service.dart"
    if svc.exists():
        t = svc.read_text(encoding="utf-8")
        if "requestExactAlarmPermission()" in t:
            t = t.replace(
                "requestExactAlarmPermission()",
                "requestExactAlarmsPermission()",
            )
            svc.write_text(t, encoding="utf-8")
            print("actualizado: reminder_service.dart (plural)")
        else:
            print("sin cambios: reminder_service.dart")

    # 2. Añadir receivers al AndroidManifest.xml
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        t = manifest.read_text(encoding="utf-8")
        receiver_block = (
            '        <receiver android:exported="false" ' +
            'android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />' + NL +
            '        <receiver android:exported="false" ' +
            'android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">' + NL +
            '            <intent-filter>' + NL +
            '                <action android:name="android.intent.action.BOOT_COMPLETED"/>' + NL +
            '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>' + NL +
            '                <action android:name="android.intent.action.QUICKBOOT_POWERON" />' + NL +
            '                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>' + NL +
            '            </intent-filter>' + NL +
            '        </receiver>'
        )
        if "ScheduledNotificationReceiver" not in t:
            # insertar antes de </application>
            t = t.replace(
                "    </application>",
                receiver_block + NL + "    </application>",
                1,
            )
            manifest.write_text(t, encoding="utf-8")
            print("actualizado: AndroidManifest.xml (receivers)")
        else:
            print("sin cambios: AndroidManifest.xml (receivers ya presentes)")
    else:
        print("ERROR: no existe AndroidManifest.xml")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix receivers notificaciones + plural' && git push")

if __name__ == "__main__":
    main()

