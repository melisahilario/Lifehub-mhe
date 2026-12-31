#!/usr/bin/env python3
from pathlib import Path

p = Path("android/app/build.gradle.kts")
text = p.read_text(encoding="utf-8")

old = 'plugins {\n    id("com.android.application")\n    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.\n    id("dev.flutter.flutter-gradle-plugin")\n}'

new = 'plugins {\n    id("com.android.application")\n    id("org.jetbrains.kotlin.android")\n    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.\n    id("dev.flutter.flutter-gradle-plugin")\n}'

if old in text:
    text = text.replace(old, new)
    p.write_text(text, encoding="utf-8")
    print("actualizado:", p)
else:
    print("No se encontró el bloque plugins esperado. Revisa el archivo manualmente.")
