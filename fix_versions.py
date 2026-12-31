#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import re
from pathlib import Path

ROOT = Path(".")

def update_file(path, replacements):
    p = ROOT / path
    if not p.exists():
        print(f"ERROR: no existe {path}")
        return
    text = p.read_text(encoding="utf-8")
    original = text
    for old, new in replacements:
        text = text.replace(old, new)
    if text != original:
        p.write_text(text, encoding="utf-8")
        print(f"actualizado: {path}")
    else:
        print(f"sin cambios: {path}")

def main():
    # 1. settings.gradle.kts -> AGP 8.7.3 y Kotlin 2.0.21
    update_file("android/settings.gradle.kts", [
        ('id("com.android.application") version "9.3.1" apply false',
         'id("com.android.application") version "8.7.3" apply false'),
        ('id("org.jetbrains.kotlin.android") version "2.4.20" apply false',
         'id("org.jetbrains.kotlin.android") version "2.0.21" apply false'),
    ])

    # 2. gradle-wrapper.properties -> Gradle 8.10.2
    update_file("android/gradle/wrapper/gradle-wrapper.properties", [
        ('gradle-9.', 'gradle-8.10.2-bin.zip#'),
    ])
    # Nota: la sustitución anterior es genérica; para asegurar, reescribimos la línea distributionUrl
    p = ROOT / "android/gradle/wrapper/gradle-wrapper.properties"
    if p.exists():
        text = p.read_text(encoding="utf-8")
        text = re.sub(
            r'^distributionUrl=.*$',
            r'distributionUrl=https\\://services.gradle.org/distributions/gradle-8.10.2-bin.zip',
            text,
            flags=re.MULTILINE,
        )
        p.write_text(text, encoding="utf-8")
        print("actualizado: android/gradle/wrapper/gradle-wrapper.properties (distributionUrl)")

    # 3. android/build.gradle.kts -> si contiene versiones de plugins, ajustarlas
    p = ROOT / "android/build.gradle.kts"
    if p.exists():
        text = p.read_text(encoding="utf-8")
        text = text.replace(
            'id("com.android.application") version "9.3.1" apply false',
            'id("com.android.application") version "8.7.3" apply false',
        )
        text = text.replace(
            'id("org.jetbrains.kotlin.android") version "2.4.20" apply false',
            'id("org.jetbrains.kotlin.android") version "2.0.21" apply false',
        )
        p.write_text(text, encoding="utf-8")
        print("revisado: android/build.gradle.kts")

    print("\nListo. Ahora: git add . && git commit -m 'Fix versiones Gradle/AGP/Kotlin' && git push")

if __name__ == "__main__":
    main()
