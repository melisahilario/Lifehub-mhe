#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. android/settings.gradle.kts -> añadir plugin compose con versión
    settings = ROOT / "android/settings.gradle.kts"
    if settings.exists():
        t = settings.read_text(encoding="utf-8")
        if "org.jetbrains.kotlin.plugin.compose" not in t:
            lines = t.splitlines()
            new_lines = []
            inserted = False
            for line in lines:
                new_lines.append(line)
                if "org.jetbrains.kotlin.android" in line and not inserted:
                    indent = line[:len(line) - len(line.lstrip())]
                    new_lines.append(
                        indent + 'id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false'
                    )
                    inserted = True
            if inserted:
                t = NL.join(new_lines) + NL
                settings.write_text(t, encoding="utf-8")
                print("actualizado: android/settings.gradle.kts (plugin compose con versión)")
            else:
                print("ERROR: no se encontró kotlin.android en settings.gradle.kts")
        else:
            print("sin cambios: android/settings.gradle.kts")
    else:
        print("ERROR: no existe android/settings.gradle.kts")

    # 2. android/app/build.gradle.kts -> aplicar plugin sin versión
    app_gradle = ROOT / "android/app/build.gradle.kts"
    if app_gradle.exists():
        t = app_gradle.read_text(encoding="utf-8")
        if 'id("org.jetbrains.kotlin.plugin.compose")' not in t:
            t = t.replace(
                'id("org.jetbrains.kotlin.android")',
                'id("org.jetbrains.kotlin.android")' + NL +
                '    id("org.jetbrains.kotlin.plugin.compose")',
            )
            app_gradle.write_text(t, encoding="utf-8")
            print("actualizado: android/app/build.gradle.kts (plugin compose sin versión)")
        else:
            print("sin cambios: android/app/build.gradle.kts")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: plugin compose en settings.gradle.kts' && git push")

if __name__ == "__main__":
    main()
