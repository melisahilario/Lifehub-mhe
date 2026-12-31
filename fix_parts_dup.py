#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path
import re

ROOT = Path(".")

def main():
    p = ROOT / "lib/modules/habits/widgets/habit_card.dart"
    if not p.exists():
        print("ERROR: no existe habit_card.dart")
        return
    t = p.read_text(encoding="utf-8")

    # Eliminar declaraciones duplicadas de 'final parts = <String>[];'
    # dejando solo la primera
    pattern = re.compile(r'(\s*final parts = <String>\[\];\s*)+')
    matches = list(pattern.finditer(t))
    if not matches:
        print("No se encontró 'final parts = <String>[];'")
        return
    if len(matches) == 1:
        print("Solo hay una declaración, sin cambios")
        return

    # Reemplazar todas las secuencias por una sola
    t = pattern.sub(r'\n    final parts = <String>[];\n', t, count=1)
    # Quitar las restantes
    t = pattern.sub('', t)

    p.write_text(t, encoding="utf-8")
    print("actualizado: habit_card.dart (parts duplicado eliminado)")
    print("\nListo. Ahora: git add . && git commit -m 'Fix parts duplicado' && git push")

if __name__ == "__main__":
    main()
