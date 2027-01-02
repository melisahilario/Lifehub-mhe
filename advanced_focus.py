#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def main():
    # 1. Crear carpeta y assets vacíos
    audio = ROOT / "assets/audio"
    audio.mkdir(parents=True, exist_ok=True)
    for name in ["rain.mp3", "brown.mp3", "fire.mp3"]:
        f = audio / name
        if not f.exists():
            f.write_bytes(b"")
            print("creado (placeholder):", f)

    # 2. pubspec.yaml -> declarar assets
    pub = ROOT / "pubspec.yaml"
    if pub.exists():
        t = pub.read_text(encoding="utf-8")
        if "assets/audio/" not in t:
            t = t.replace(
                "flutter:" + NL +
                "  uses-material-design: true",
                "flutter:" + NL +
                "  uses-material-design: true" + NL +
                "  assets:" + NL +
                "    - assets/audio/",
            )
            pub.write_text(t, encoding="utf-8")
            print("actualizado: pubspec.yaml (assets/audio)")

    # 3. focus_page.dart -> conectar AudioPlayer real
    p = ROOT / "lib/modules/habits/pages/focus_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "await _player.setSource" not in t:
            t = t.replace(
                "    // Placeholder: los assets reales se añadirían en assets/audio/" + NL +
                "    // await _player.setSource(AssetSource('audio/$s.mp3'));" + NL +
                "    // await _player.resume();",
                "    try {" + NL +
                "      await _player.setSource(AssetSource('audio/$s.mp3'));" + NL +
                "      await _player.resume();" + NL +
                "    } catch (_) {" + NL +
                "      // asset no disponible; se ignora" + NL +
                "    }",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: focus_page.dart (AudioPlayer real)")

    print(NL + "Script 3 (Foco avanzado) aplicado.")
    print("Nota: pon los MP3 reales en assets/audio/ para que suenen.")

if __name__ == "__main__":
    main()

