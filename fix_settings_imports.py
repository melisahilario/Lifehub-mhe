#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    p = ROOT / "lib/modules/habits/pages/settings_page.dart"
    if not p.exists():
        print("ERROR: no existe settings_page.dart")
        return
    t = p.read_text(encoding="utf-8")
    changed = False
    if "import 'dart:io';" not in t:
        t = "import 'dart:io';" + NL + t
        changed = True
    if "package:path_provider/path_provider.dart" not in t:
        # insertar tras la primera línea de import existente
        lines = t.splitlines()
        for i, line in enumerate(lines):
            if line.startswith("import "):
                lines.insert(i + 1, "import 'package:path_provider/path_provider.dart';")
                break
        else:
            lines.insert(0, "import 'package:path_provider/path_provider.dart';")
        t = NL.join(lines) + NL
        changed = True
    if changed:
        p.write_text(t, encoding="utf-8")
        print("actualizado: settings_page.dart (imports)")
    else:
        print("sin cambios: settings_page.dart")
    print(NL + "Listo. Ahora: git add . && git commit -m 'Fix imports settings_page' && git push")

if __name__ == "__main__":
    main()
