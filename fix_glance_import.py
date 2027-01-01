#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    p = ROOT / "android/app/src/main/kotlin/com/example/lifehub/HabitWidget.kt"
    if not p.exists():
        print("ERROR: no existe HabitWidget.kt")
        return

    t = p.read_text(encoding="utf-8")

    # Añadir el import si no existe
    if "androidx.glance.state.GlanceStateDefinition" not in t:
        t = t.replace(
            "import androidx.glance.appwidget.GlanceAppWidget",
            "import androidx.glance.appwidget.GlanceAppWidget" + NL +
            "import androidx.glance.state.GlanceStateDefinition",
        )
        p.write_text(t, encoding="utf-8")
        print("actualizado: HabitWidget.kt (import GlanceStateDefinition)")
    else:
        print("sin cambios: el import ya existe")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix: import GlanceStateDefinition' && git push")

if __name__ == "__main__":
    main()
