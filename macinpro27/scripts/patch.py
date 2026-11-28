#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Parchea la copia aislada MacInPro27. Idempotente, sin sudo y sin red."""
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(os.environ.get("MACINPRO27_QML", "~/.config/quickshell/MacInPro27")).expanduser()
EXTS = {".qml", ".py", ".sh", ".js", ".json", ".md", ".conf", ".ini", ".txt"}

SIMPLE = [
    ("qs -c shell27", "qs -c MacInPro27"),
    (".config/quickshell/shell27", ".config/quickshell/MacInPro27"),
    (".config/shell27", ".config/macinpro27"),
    (".local/share/shell27", ".local/share/macinpro27"),
    (".config/macbar", ".config/macinpro27/macbar"),
    (".config/macdock", ".config/macinpro27/macdock"),
    (".config/macwidgets", ".config/macinpro27/macwidgets"),
    (".config/macshell", ".config/macinpro27/macshell"),
    (".config/hypr-shell27", ".config/hypr-macinpro27"),
    ('text: "shell27"', 'text: "MacInPro27"'),
    ("Welcome to shell27", "Welcome to MacInPro27"),
    ("shell27 Update", "MacInPro27 Update"),
    ('text: "Your Mac is loading..."', 'text: "Your Mac is loading…"'),
]

# Enlaces a piezas externas que no nos pertenecen: se dejan en su sitio real.
RESTORE = [
    (".config/hypr-macinpro27", ".config/hypr-shell27"),
    (".config/quickshell/MacInPro27-lock", ".config/quickshell/shell27-lock"),
    ("qs -c MacInPro27-lock", "qs -c shell27-lock"),
    ("~/.config/quickshell/MacInPro27/venv/bin/edge-tts", "~/.local/share/shell27/venv/bin/edge-tts"),
    ('readonly property string installer: Quickshell.env("HOME") + "/.local/share/macinpro27/bin/shell27-install"',
     'readonly property string installer: ""'),
    ('var inst = Quickshell.env("HOME") + "/.local/share/macinpro27/install.sh";',
     'Quickshell.execDetached(["notify-send", "-a", "MacInPro27", "Instalación de dependencias desactivada en MacInPro27"]); return;'),
]


def replace_in_file(p, old, new):
    try:
        s = p.read_text(encoding="utf-8", errors="surrogateescape")
    except (OSError, UnicodeError):
        return 0
    n = s.count(old)
    if n:
        p.write_text(s.replace(old, new), encoding="utf-8", errors="surrogateescape")
    return n


def main():
    if not ROOT.is_dir():
        print("Falta", ROOT, file=sys.stderr)
        return 1
    total = 0
    for p in ROOT.rglob("*"):
        if not p.is_file() or p.suffix.lower() not in EXTS:
            continue
        for old, new in SIMPLE + RESTORE:
            total += replace_in_file(p, old, new)

    # Siri: sin wake word ni streaming continuo; mic sólo bajo acción explícita.
    daemon = ROOT / "scripts/siri_daemon.py"
    if daemon.exists():
        s = daemon.read_text(encoding="utf-8", errors="surrogateescape")
        s, n1 = re.subn(r'^\s*"wake_words": \[[^\]]*\],', '    "wake_words": [],', s, count=1, flags=re.MULTILINE)
        s, n2 = re.subn(r'^\s*"live_voice_streaming": True,', '    "live_voice_streaming": False,', s, count=1, flags=re.MULTILINE)
        s, n3 = re.subn(r'^\s*"api_key": os\.getenv\([^\n]*', '    "api_key": os.getenv("GEMINI_API_KEY", ""),', s, count=1, flags=re.MULTILINE)
        if n1 or n2 or n3:
            daemon.write_text(s, encoding="utf-8", errors="surrogateescape")
            total += n1 + n2 + n3

    # Power profile: TLP manda; PPD queda enmascarado y no se invoca desde el QML.
    dock = ROOT / "panels/MacDock.qml"
    if dock.exists():
        s = dock.read_text(encoding="utf-8", errors="surrogateescape")
        old_get = 'Process { id: ppGet; command: ["powerprofilesctl", "get"]; stdout: StdioCollector { onStreamFinished: batPane.profile = text.trim() } }'
        new_get = 'Process { id: ppGet; command: ["sh", "-c", "cat /sys/firmware/acpi/platform_profile 2>/dev/null || echo balanced"]; stdout: StdioCollector { onStreamFinished: { var p = text.trim(); batPane.profile = p === "low-power" ? "power-saver" : p === "performance" ? "performance" : "balanced"; } } }'
        old_set = 'onPicked: i => { var p = ["power-saver", "balanced", "performance"][i]; Quickshell.execDetached(["powerprofilesctl", "set", p]); batPane.profile = p; }'
        new_set = 'onPicked: i => { Quickshell.execDetached(["notify-send", "-a", "MacInPro27", "Power profiles stay with TLP; power-profiles-daemon is masked"]); }'
        before = s
        s = s.replace(old_get, new_get).replace(old_set, new_set)
        if s != before:
            dock.write_text(s, encoding="utf-8", errors="surrogateescape")
            total += 2

    # Installer QML: quitar la capacidad de instalar paquetes con pkexec.
    installer = ROOT / "apps/Installer.qml"
    if installer.exists():
        s = installer.read_text(encoding="utf-8", errors="surrogateescape")
        old = 'installProc.command = ["sh", "-c", "pkexec pacman \\"$@\\" 2>&1; echo \\"[exit $?]\\"", "sh"].concat(args);'
        if old in s:
            s = s.replace(old, 'installProc.command = ["notify-send", "-a", "MacInPro27", "Instalación de paquetes desactivada en MacInPro27"];')
            total += 1
            installer.write_text(s, encoding="utf-8", errors="surrogateescape")

    # Saludo de primera vez: regla propia, texto nuestro y fondo propio.
    welcome = ROOT / "apps/SetupAssistant.qml"
    if welcome.exists():
        s = welcome.read_text(encoding="utf-8", errors="surrogateescape")
        pairs = [
            ('shell27_welcome_rule = shell27_welcome_rule or ', 'macinpro27_welcome_rule = macinpro27_welcome_rule or '),
            ('shell27_welcome_rule = ', 'macinpro27_welcome_rule = '),
            ('name = "shell27-welcome-float", match = { title = "^(Welcome to MacInPro27|MacInPro27 Update)$" }',
             'name = "macinpro27-welcome-float", match = { title = "^(Hola, MacInPro27|MacInPro27 Update)$" }'),
            ('title: root.welcomeUpdate ? "MacInPro27 Update" : "Welcome to MacInPro27"',
             'title: root.welcomeUpdate ? "MacInPro27 Update" : "Hola, MacInPro27"'),
            ('text: root.welcomeUpdate ? "Updated to " + root.updateVersion : "Welcome to MacInPro27"',
             'text: root.welcomeUpdate ? "Actualizado a " + root.updateVersion : "Hola, MacInPro27"'),
            ('? "The update is ready. Your settings and personal files were kept."',
             '? "Listo. Tus ajustes, atajos y archivos siguen donde los dejaste."'),
            (': "A macOS-inspired desktop shell for Hyprland. Choose a starting appearance, then personalize the rest in System Settings."',
             ': "Tu escritorio propio, hecho en Mexicali. Elige cómo se ve al empezar; lo demás lo ajustamos después, sin instalar nada ni mover tu fondo."'),
            ('text: "Appearance"', 'text: "Apariencia"'),
            ('text: "Accent color"', 'text: "Color de acento"'),
            ('text: "Open Settings"', 'text: "Abrir ajustes"'),
            ('text: "Done"', 'text: "Listo"'),
            ('            if (bar.wallpaperAppearance === "auto" && bar.wpApplyAppearance) bar.wpApplyAppearance();\n', ''),
        ]
        before = s
        for old, new in pairs:
            s = s.replace(old, new)
        anchor = ('            border.color: root.bar && !root.bar.darkMode ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(1, 1, 1, 0.16)\n\n'
                  '            Item {')
        with_image = ('            border.color: root.bar && !root.bar.darkMode ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(1, 1, 1, 0.16)\n\n'
                      '            Image {\n'
                      '                anchors.fill: parent\n'
                      '                source: Qt.resolvedUrl("../assets/welcome-glass.svg")\n'
                      '                fillMode: Image.PreserveAspectCrop\n'
                      '                asynchronous: true\n'
                      '                opacity: 0.55\n'
                      '            }\n\n'
                      '            Item {')
        s = s.replace(anchor, with_image)
        if s != before:
            welcome.write_text(s, encoding="utf-8", errors="surrogateescape")
            total += 1

    # Siri: el estado persistente tampoco debe guardar wake word ni mic continuo.
    siri_json = ROOT / "settings/siri_settings.json"
    if siri_json.exists():
        try:
            data = json.loads(siri_json.read_text(encoding="utf-8"))
            before = dict(data)
            data["wake_word_enabled"] = False
            data["live_voice_streaming"] = False
            data["wake_words"] = []
            if data != before:
                siri_json.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
                total += 1
        except (OSError, ValueError):
            pass

    ai_settings = ROOT / "modules/AppleIntelligenceSettings.qml"
    if ai_settings.exists():
        s = ai_settings.read_text(encoding="utf-8", errors="surrogateescape")
        old = s
        s = s.replace('root.siriEnabled && root.wakeWordEnabled ? "--start-daemon" : "--stop-daemon"', '"--stop-daemon"')
        s = s.replace('wake_word_enabled: root.wakeWordEnabled,', 'wake_word_enabled: false,')
        s = s.replace('live_voice_streaming: root.liveVoiceStreaming,', 'live_voice_streaming: false,')
        s = s.replace('wake_words: ["hey siri", "siri"],', 'wake_words: [],')
        s = s.replace('"qs", "-c", "shell27", "ipc", "call", "siri", "state", "idle"',
                      '"qs", "-c", "MacInPro27", "ipc", "call", "siri", "state", "idle"')
        if s != old:
            ai_settings.write_text(s, encoding="utf-8", errors="surrogateescape")
            total += 1

    # Asistente completo: se instala desde nuestra propia fuente, de forma idempotente.
    our_welcome = ROOT / "assets/SetupAssistant.qml"
    installed_welcome = ROOT / "apps/SetupAssistant.qml"
    if our_welcome.exists():
        data = our_welcome.read_bytes()
        if not installed_welcome.exists() or installed_welcome.read_bytes() != data:
            installed_welcome.write_bytes(data)
            total += 1

    print("MacInPro27: %d reemplazos aplicados en %s" % (total, ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
