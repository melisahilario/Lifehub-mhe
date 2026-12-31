#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. settings_repository.dart -> añadir import sqflite
    p = ROOT / "lib/core/db/settings_repository.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "package:sqflite/sqflite.dart" not in t:
            lines = t.splitlines()
            for i, line in enumerate(lines):
                if line.startswith("import "):
                    lines.insert(i, "import 'package:sqflite/sqflite.dart';")
                    break
            else:
                lines.insert(0, "import 'package:sqflite/sqflite.dart';")
            t = NL.join(lines) + NL
            p.write_text(t, encoding="utf-8")
            print("actualizado: settings_repository.dart (import sqflite)")
        else:
            print("sin cambios: settings_repository.dart")

    # 2. theme_provider.dart -> toARGB32 -> value
    p = ROOT / "lib/modules/habits/providers/theme_provider.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "toARGB32" in t:
            t = t.replace("toARGB32()", "value")
            p.write_text(t, encoding="utf-8")
            print("actualizado: theme_provider.dart (toARGB32 -> value)")
        else:
            print("sin cambios: theme_provider.dart")

    # 3. settings_page.dart -> toARGB32 -> value
    p = ROOT / "lib/modules/habits/pages/settings_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "toARGB32" in t:
            t = t.replace("toARGB32()", "value")
            p.write_text(t, encoding="utf-8")
            print("actualizado: settings_page.dart (toARGB32 -> value)")
        else:
            print("sin cambios: settings_page.dart")

    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix toARGB32 y ConflictAlgorithm' && git push")

if __name__ == "__main__":
    main()
