#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path
import re

ROOT = Path(".")

def main():
    gradle = ROOT / "android/app/build.gradle.kts"
    if not gradle.exists():
        print("ERROR: no existe android/app/build.gradle.kts")
        return

    t = gradle.read_text(encoding="utf-8")

    # 1. Cambiar minSdk = flutter.minSdkVersion -> minSdk = 23
    if "minSdk = flutter.minSdkVersion" in t:
        t = t.replace(
            "minSdk = flutter.minSdkVersion",
            "minSdk = 23",
        )
        print("actualizado: minSdk = 23")
    elif re.search(r"minSdk\s*=\s*21", t):
        t = re.sub(r"minSdk\s*=\s*21", "minSdk = 23", t)
        print("actualizado: minSdk 21 -> 23")
    elif "minSdk = 23" in t:
        print("sin cambios: minSdk ya es 23")
    else:
        print("AVISO: no se encontró minSdk; revísalo manualmente")

    # 2. Asegurar ndkVersion (opcional, elimina el warning)
    if 'ndkVersion = "27.0.12077973"' not in t:
        if "ndkVersion" in t:
            t = re.sub(
                r'ndkVersion\s*=\s*"[^"]*"',
                'ndkVersion = "27.0.12077973"',
                t,
            )
            print("actualizado: ndkVersion = 27.0.12077973")
        else:
            t = t.replace(
                "android {",
                'android {' + chr(10) + '    ndkVersion = "27.0.12077973"',
                1,
            )
            print("añadido: ndkVersion = 27.0.12077973")
    else:
        print("sin cambios: ndkVersion ya es 27")

    gradle.write_text(t, encoding="utf-8")
    print("\nListo. Ahora: git add . && git commit -m 'Fix: minSdk 23 + ndkVersion 27' && git push")

if __name__ == "__main__":
    main()
