#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. android/settings.gradle.kts -> Kotlin 2.2.0
    settings = ROOT / "android/settings.gradle.kts"
    if settings.exists():
        t = settings.read_text(encoding="utf-8")
        t = t.replace(
            'id("org.jetbrains.kotlin.android") version "2.0.21" apply false',
            'id("org.jetbrains.kotlin.android") version "2.2.0" apply false',
        )
        t = t.replace(
            'id("org.jetbrains.kotlin.plugin.compose") version "2.0.21" apply false',
            'id("org.jetbrains.kotlin.plugin.compose") version "2.2.0" apply false',
        )
        settings.write_text(t, encoding="utf-8")
        print("actualizado: android/settings.gradle.kts (Kotlin 2.2.0)")

    # 2. android/app/build.gradle.kts -> por si tiene versión explícita
    app = ROOT / "android/app/build.gradle.kts"
    if app.exists():
        t = app.read_text(encoding="utf-8")
        t = t.replace('version "2.0.21"', 'version "2.2.0"')
        app.write_text(t, encoding="utf-8")
        print("revisado: android/app/build.gradle.kts")

    print(NL + "Listo. Ahora: flutter pub get && git add . && git commit -m 'Fix: Kotlin 2.2.0 para package_info_plus' && git push")

if __name__ == "__main__":
    main()
