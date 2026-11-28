#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Parchea la copia aislada MacShellTahoe27 con el perfil protegido de shell27.

Fuente única de verdad: los originales de ~/.local/share/shell27-custom.
Idempotente: si el texto ya está puesto, no lo repite.
No instala nada, no usa sudo y no toca ~/.config/quickshell/MacShell.
"""
import os
import re
import shutil
from pathlib import Path

ROOT = Path(os.environ.get("TAHOE27_QML", "~/.config/quickshell/MacShellTahoe27")).expanduser()
ORIGINAL = Path(os.environ.get("TAHOE27_ORIG", str(ROOT) + ".original"))


def edit(rel, old, new):
    p = ROOT / rel
    if not p.exists():
        return " Falta %s" % rel
    if str(ORIGINAL) != str(ROOT) and not (ORIGINAL / rel).exists():
        (ORIGINAL / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, ORIGINAL / rel)
    s = p.read_text(encoding="utf-8", errors="surrogateescape")
    if new.strip() and new.strip() in s:
        return " Ya %s" % rel
    if old not in s:
        return " No encuentro patrón en %s" % rel
    p.write_text(s.replace(old, new, 1), encoding="utf-8", errors="surrogateescape")
    return " Parcheado %s" % rel


def patch_bar():
    p = ROOT / "MacBar.qml"
    if not p.exists():
        return " Falta MacBar.qml"
    if str(ORIGINAL) != str(ROOT) and not (ORIGINAL / "MacBar.qml").exists():
        ORIGINAL.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, ORIGINAL / "MacBar.qml")
    s = p.read_text(encoding="utf-8", errors="surrogateescape")
    changes = 0
    old_alias = 'readonly property var appAliases: ({ "swift":'
    if old_alias in s and '"applemusic"' not in s:
        s = s.replace(old_alias, 'readonly property var appAliases: ({ "applemusic": "applemusic", "swift":', 1)
        changes += 1
    if "powerprofilesctl get" in s:
        s = s.replace('"powerprofilesctl get 2>/dev/null || echo balanced; "',
                      '"powerprofilesctl get 2>/dev/null || { [ -x /usr/bin/tlp ] && echo balanced || echo unknown; }; "')
        s = s.replace('"powerprofilesctl set \\"$1\\" 2>&1 >/dev/null; echo \\"[now $(powerprofilesctl get 2>/dev/null)]\\""',
                      '"if command -v powerprofilesctl >/dev/null 2>&1; then powerprofilesctl set \\"$1\\" 2>&1 >/dev/null; echo \\"[now $(powerprofilesctl get 2>/dev/null)]\\"; else echo \\"[now $(cat /sys/firmware/acpi/platform_profile 2>/dev/null || echo balanced))]\\"; fi"')
        changes += 1
    if "/usr/local/bin/shell27-eq-ctl" not in s:
        marker = "    property bool ccVisible: false\n"
        if marker in s:
            s = s.replace(marker, marker + """    // >>> tahoe27: ecualizador de 6 biquads nativos, sin efectos externos <<<
    property string eqPreset: "off"
    property var eqPresets: ["off", "bass", "vocal", "treble", "movie", "night", "custom"]
    Process {
        id: eqStatusProc
        command: ["/usr/local/bin/shell27-eq-ctl", "status"]
        stdout: StdioCollector { onStreamFinished: { var m = /preset\\s*=\\s*([a-z]+)/.exec(text); if (m) root.eqPreset = m[1]; } }
    }
    Timer { interval: 3000; repeat: true; running: true; onTriggered: if (!eqStatusProc.running) eqStatusProc.running = true }
    function setEq(p) {
        Quickshell.execDetached(["/usr/local/bin/shell27-eq-ctl", "preset", p]);
        root.eqPreset = p;
        root.notify("EQ: " + p);
    }
    // <<< tahoe27 >>>
""", 1)
            changes += 1
    if changes:
        p.write_text(s, encoding="utf-8", errors="surrogateescape")
        return " Parcheado MacBar.qml (%d bloques)" % changes
    return " MacBar.qml sin cambios"


def patch_dock():
    p = ROOT / "MacDock.qml"
    if not p.exists():
        return " Falta MacDock.qml"
    if str(ORIGINAL) != str(ROOT) and not (ORIGINAL / "MacDock.qml").exists():
        shutil.copy2(p, ORIGINAL / "MacDock.qml")
    s = p.read_text(encoding="utf-8", errors="surrogateescape")
    changes = 0
    if "macshell-applemusic" in s:
        s = s.replace('"org.kde.dolphin", "macshell-applemusic", "macshell-photos",',
                      '"org.kde.dolphin", "macshell-photos",')
        s, n = re.subn(r'^(\s*)readonly property var appAliases: \([^\n]*\)$',
                       r'\1readonly property var appAliases: ({}) // tahoe27: Apple Music/Cider desactivado',
                       s, count=1, flags=re.MULTILINE)
        if not n:
            s = s.replace('"macshell-applemusic"', '""')
        s = s.replace('// Finder and Apple Music belong in the Dock; a Dock pinned before they existed gets them once, up front',
                      '// tahoe27: Finder pertenece al Dock; Apple Music queda fuera')
        s = s.replace('var add = ["org.kde.dolphin", "macshell-applemusic"], front = [];',
                      'var add = ["org.kde.dolphin"], front = [];')
        changes += 1
    if "tahoe27: Siri" not in s:
        marker = "    readonly property var appAliases:"
        if marker in s:
            s = s.replace(marker, """    // >>> tahoe27: Siri sin wake word, sólo Type-to-Siri <<<
    property bool siriTyping: false
    function typeToSiri(text) {
        if (!text || !text.trim()) return;
        if (root.bar) root.bar.notify("tahoe27", "Siri: " + text.trim());
        Quickshell.execDetached(["/usr/local/bin/tahoe27-siri-type", text.trim()]);
    }
    // <<< tahoe27 >>>
    """ + marker, 1)
            changes += 1
    if changes:
        p.write_text(s, encoding="utf-8", errors="surrogateescape")
        return " Parcheado MacDock.qml (%d bloques)" % changes
    return " MacDock.qml sin cambios"


def patch_shell():
    return edit("shell.qml",
                'ShellRoot {\n',
                '''ShellRoot {
    // >>> tahoe27: IPC propios, sumados a los de MacShell (no duplican gaming) <<<
    property bool ecoMode: false
    property bool goldbergOn: false
    function toggleEco() {
        ecoMode = !ecoMode;
        if (ecoMode) {
            Quickshell.execDetached(["/usr/local/bin/tahoe27-ctl", "eco", "on"]);
            macBar.notify("tahoe27", "Eco activo (TLP intacto)");
        } else {
            Quickshell.execDetached(["/usr/local/bin/tahoe27-ctl", "eco", "off"]);
            macBar.notify("tahoe27", "Eco desactivado");
        }
    }
    function toggleGoldberg() {
        goldbergOn = !goldbergOn;
        Quickshell.execDetached(["goldberg", "toggle"]);
        macBar.notify("tahoe27", goldbergOn ? "Goldberg activo" : "Goldberg inactivo");
    }
    IpcHandler {
        target: "eco"
        function toggle(): void { toggleEco(); }
        function enable(): void { if (!ecoMode) toggleEco(); }
        function disable(): void { if (ecoMode) toggleEco(); }
    }
    IpcHandler {
        target: "goldberg"
        function toggle(): void { toggleGoldberg(); }
    }
    IpcHandler {
        target: "tahoe27ui"
        function bar(): void { macBar.barEnabled = !macBar.barEnabled; }
        function dock(): void { macDock.dockEnabled = !macDock.dockEnabled; }
    }
    IpcHandler {
        target: "siri"
        function type(text: string): void { macDock.typeToSiri(text); }
    }
    // <<< tahoe27 >>>
''')


def patch_lock():
    return edit("MacLock/shell.qml", 'target: "lockscreen"', 'target: "maclock"')


def patch_airdrop_qml():
    return edit("AirDrop.qml",
                'readonly property string helper: home + "/.config/hypr-macshell/scripts/macshell-airdrop.py"',
                'readonly property string helper: home + "/.local/share/tahoe27/scripts/macshell-airdrop.py"')


def patch_airdrop():
    # El QML aislado apunta a este helper; nunca al de la sesión diaria.
    p = Path(os.environ.get("TAHOE27_AIRDROP", "~/.local/share/tahoe27/scripts/macshell-airdrop.py")).expanduser()
    if not p.exists():
        return " Falta %s" % p
    s = p.read_text(encoding="utf-8", errors="surrogateescape")
    changes = 0
    if '"protocol": "https"' not in s:
        s = s.replace('"protocol": "http"', '"protocol": "https"')
        changes += 1
    old_identity = 'IDENTITY = os.path.join(os.path.expanduser("~"), ".local", "share", "macshell", "airdrop")'
    if old_identity in s:
        s = s.replace(old_identity,
                      'IDENTITY = os.path.join(os.path.expanduser("~"), ".local", "share", "tahoe27", "airdrop")')
        changes += 1
    old_log = 'LOG = os.path.join(os.path.expanduser("~"), ".cache", "macshell", "airdrop.log")'
    if old_log in s:
        s = s.replace(old_log,
                      'LOG = os.path.join(os.path.expanduser("~"), ".cache", "tahoe27", "airdrop.log")')
        changes += 1
    if changes:
        p.write_text(s, encoding="utf-8", errors="surrogateescape")
        return " AirDrop aislado: HTTPS + identidad propia (%d cambios)" % changes
    return " AirDrop ya está aislado y en HTTPS"


def main():
    print("ROOT:", ROOT)
    for fn in (patch_bar, patch_dock, patch_shell, patch_lock, patch_airdrop_qml, patch_airdrop):
        try:
            print(fn.__name__ + ":", fn())
        except Exception as e:
            print(fn.__name__ + ": error", e)
    print("Listo. Los originales quedaron en", ORIGINAL)


if __name__ == "__main__":
    main()
