#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")

def main():
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if not p.exists():
        print("ERROR: no existe habit_form_page.dart")
        return
    t = p.read_text(encoding="utf-8")

    # 1. Mover pop al finally en _save
    old_save = """      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }"""
    new_save = """      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).maybePop();
      }
    }"""
    if old_save in t:
        t = t.replace(old_save, new_save)
        print("actualizado: _save (pop en finally)")
    else:
        print("no se encontró el bloque _save esperado")

    # 2. Mover pop al finally en _delete
    old_del = """      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }"""
    new_del = """      ref.invalidate(habitsProvider);
      ref.invalidate(allLogsProvider);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).maybePop();
      }
    }"""
    if old_del in t:
        t = t.replace(old_del, new_del)
        print("actualizado: _delete (pop en finally)")
    else:
        print("no se encontró el bloque _delete esperado")

    p.write_text(t, encoding="utf-8")
    print("\nListo. Ahora: git add . && git commit -m 'Fix: pop en finally para cerrar formulario' && git push")

if __name__ == "__main__":
    main()
