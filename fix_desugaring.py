#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    gradle = ROOT / "android/app/build.gradle.kts"
    if not gradle.exists():
        print("ERROR: no existe android/app/build.gradle.kts")
        return

    t = gradle.read_text(encoding="utf-8")

    # 1. Añadir isCoreLibraryDesugaringEnabled dentro de compileOptions
    if "isCoreLibraryDesugaringEnabled" not in t:
        # Buscar el bloque compileOptions existente
        if "compileOptions {" in t:
            t = t.replace(
                "compileOptions {",
                "compileOptions {" + NL +
                "        isCoreLibraryDesugaringEnabled = true",
                1,
            )
            print("añadido: isCoreLibraryDesugaringEnabled")
        else:
            # Si no existe compileOptions, añadirlo tras android {
            t = t.replace(
                "android {",
                "android {" + NL +
                "    compileOptions {" + NL +
                "        isCoreLibraryDesugaringEnabled = true" + NL +
                "        sourceCompatibility = JavaVersion.VERSION_17" + NL +
                "        targetCompatibility = JavaVersion.VERSION_17" + NL +
                "    }",
                1,
            )
            print("añadido: bloque compileOptions con desugaring")

    # 2. Añadir coreLibraryDesugaring en dependencies
    if "coreLibraryDesugaring" not in t:
        # Buscar el bloque dependencies existente
        if "dependencies {" in t:
            t = t.replace(
                "dependencies {",
                "dependencies {" + NL +
                '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")',
                1,
            )
            print("añadido: coreLibraryDesugaring dependency")
        else:
            # Si no existe bloque dependencies, añadirlo al final
            t = t + NL + "dependencies {" + NL + \
                '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")' + NL + "}" + NL
            print("añadido: bloque dependencies con desugaring")

    gradle.write_text(t, encoding="utf-8")
    print(NL + "Listo. Ahora: git add . && git commit -m 'Activar core library desugaring' && git push")

if __name__ == "__main__":
    main()
