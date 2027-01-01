#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. android/build.gradle.kts -> añadir plugin compose apply false
    root_gradle = ROOT / "android/build.gradle.kts"
    if root_gradle.exists():
        t = root_gradle.read_text(encoding="utf-8")
        if "org.jetbrains.kotlin.plugin.compose" not in t:
            t = t.replace(
                "plugins {",
                'plugins {' + NL +
                '    id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false',
                1,
            )
            root_gradle.write_text(t, encoding="utf-8")
            print("actualizado: android/build.gradle.kts (plugin compose)")
        else:
            print("sin cambios: android/build.gradle.kts")

    # 2. android/app/build.gradle.kts -> aplicar plugin compose
    app_gradle = ROOT / "android/app/build.gradle.kts"
    if app_gradle.exists():
        t = app_gradle.read_text(encoding="utf-8")
        if 'id("org.jetbrains.kotlin.plugin.compose")' not in t:
            t = t.replace(
                '    id("org.jetbrains.kotlin.android")',
                '    id("org.jetbrains.kotlin.android")' + NL +
                '    id("org.jetbrains.kotlin.plugin.compose")',
            )
            app_gradle.write_text(t, encoding="utf-8")
            print("actualizado: android/app/build.gradle.kts (plugin compose)")
        else:
            print("sin cambios: android/app/build.gradle.kts")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: plugin Compose Compiler para Kotlin 2.0' && git push")

if __name__ == "__main__":
    main()
