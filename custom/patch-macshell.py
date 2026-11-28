#!/usr/bin/env python3
"""Mantiene el MacShell de respaldo sin cambios de automatización de Game Mode.

Se llama desde restore.sh tras cada actualización. Es idempotente y guarda el
original una sola vez en qml-originals/macshell/. No inicia MacShell: sólo
deja sus QML listos por si se necesita como respaldo.
"""
from pathlib import Path
import sys

ROOT = Path.home() / ".config/quickshell/MacShell"
ORIG = Path.home() / ".local/share/shell27-custom/qml-originals/macshell"

PATCHES = {
    "MacBar.qml": [
    ],
    "shell.qml": [
    ],
}

problems = 0
for rel, replacements in PATCHES.items():
    path = ROOT / rel
    if not path.exists():
        print(f"  ! no encontrado MacShell/{rel} (versión cambiada?)", file=sys.stderr)
        problems += 1
        continue
    text = path.read_text()
    backup = ORIG / rel
    if not backup.exists():
        backup.parent.mkdir(parents=True, exist_ok=True)
        backup.write_text(text)
    changed = False
    for old, new in replacements:
        if old in new:
            if new in text:
                continue
            if old not in text:
                print(f"  ! patrón no encontrado en MacShell/{rel}: {old[:70]}", file=sys.stderr)
                problems += 1
                continue
        else:
            if old not in text:
                if new in text:
                    continue
                print(f"  ! patrón no encontrado en MacShell/{rel}: {old[:70]}", file=sys.stderr)
                problems += 1
                continue
        text = text.replace(old, new)
        changed = True
    if changed:
        path.write_text(text)
        print(f"  ✓ parcheado MacShell/{rel}")

if problems:
    print(f"  ! {problems} patrón(es) de MacShell necesitan revisión")
    sys.exit(0)
print("  ✓ Game Mode de MacShell alineado con shell27")
