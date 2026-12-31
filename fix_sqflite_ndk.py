#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. Añadir import de sqflite a habit_repository.dart
    repo = ROOT / "lib/modules/habits/data/habit_repository.dart"
    if repo.exists():
        t = repo.read_text(encoding="utf-8")
        if "package:sqflite/sqflite.dart" not in t:
            lines = t.splitlines()
            # insertar tras la primera línea de import existente
            for i, line in enumerate(lines):
                if line.startswith("import "):
                    lines.insert(i, "import 'package:sqflite/sqflite.dart';")
                    break
            else:
                lines.insert(0, "import 'package:sqflite/sqflite.dart';")
            repo.write_text(NL.join(lines) + NL, encoding="utf-8")
            print("actualizado: habit_repository.dart (import sqflite)")
        else:
            print("sin cambios: habit_repository.dart")

    # 2. Añadir ndkVersion a android/app/build.gradle.kts
    gradle = ROOT / "android/app/build.gradle.kts"
    if gradle.exists():
        t = gradle.read_text(encoding="utf-8")
        if 'ndkVersion = "27.0.12077973"' in t:
            print("sin cambios: build.gradle.kts (ndkVersion ya presente)")
        else:
            # si ya hay una línea ndkVersion, reemplazarla; si no, insertar tras 'android {'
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
        print("ERROR: no existe android/app/build.gradle.kts")

    print(NL + "Listo. Ahora: flutter pub get && git add . && git commit -m 'Fix sqflite import y NDK' && git push")

if __name__ == "__main__":
    main()
