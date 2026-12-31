#!/usr/bin/env python3
import re
from pathlib import Path

p = Path("android/app/build.gradle.kts")
text = p.read_text(encoding="utf-8")

# Eliminar el bloque kotlin { compilerOptions { ... } } problemático
text = re.sub(
    r'kotlin\s*\{\s*compilerOptions\s*\{[^}]*jvmTarget[^}]*\}\s*\}',
    '',
    text,
    flags=re.DOTALL,
)

# Añadir kotlinOptions dentro del bloque android si no existe
if 'kotlinOptions' not in text and 'android {' in text:
    text = text.replace(
        'android {',
        'android {\n    kotlinOptions {\n        jvmTarget = "17"\n    }\n',
        1,
    )

p.write_text(text, encoding="utf-8")
print("actualizado:", p)

