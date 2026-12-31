#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    p = ROOT / "lib/modules/habits/widgets/habit_card.dart"
    if not p.exists():
        print("ERROR: no existe habit_card.dart")
        return
    t = p.read_text(encoding="utf-8")

    # Si no hay ninguna declaración de parts, insertarla tras "_subtitle() {"
    if "final parts = <String>[];" not in t:
        t = t.replace(
            "  String _subtitle() {",
            "  String _subtitle() {" + NL + "    final parts = <String>[];",
            1,
        )
        p.write_text(t, encoding="utf-8")
        print("actualizado: habit_card.dart (parts restaurado)")
    else:
        print("sin cambios: habit_card.dart (parts ya existe)")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: restaurar parts en _subtitle' && git push")

if __name__ == "__main__":
    main()
