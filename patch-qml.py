#!/usr/bin/env python3
"""Corrige los warnings QML conocidos de shell27. Se vuelve a aplicar tras cada
actualización desde restore.sh; es idempotente y guarda el original una vez."""
from pathlib import Path
import sys

ROOT = Path.home() / ".config/quickshell/shell27"
ORIG = Path.home() / ".local/share/shell27-custom/qml-originals"

PATCHES = {
    "apps/FinderApp.qml": [
        ("anchors.left: colFlick.left", "anchors.left: parent.left"),
        ("anchors.right: colFlick.right", "anchors.right: parent.right"),
        ("anchors.bottom: colFlick.bottom", "anchors.bottom: parent.bottom"),
        (
            ': (single.kind + " — " + (single.isDir ? single.sizeText : root.formatBytes(single.size)))',
            ': (single ? single.kind + " — " + (single.isDir ? single.sizeText : root.formatBytes(single.size)) : "")',
        ),
        (
            r'''        return 'window = "title:^(' + win.title.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + ')$"';''',
            r'''        var t = win.title.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
                                         .replace(/\\/g, "\\\\")
                                         .replace(/"/g, '\\"');
        return 'window = "title:^(' + t + ')$"';''',
        ),
        (
            '                            source: qlCard.qlItem ? ("file://" + (qlCard.qlItem.isImage ? qlCard.qlItem.path : qlCard.qlItem.thumb)) : ""',
            '                            source: {\n                                var p = qlCard.qlItem ? (qlCard.qlItem.isImage ? qlCard.qlItem.path : qlCard.qlItem.thumb) : "";\n                                if (!p || String(p).charAt(String(p).length - 1) === "/") return "";\n                                return "file://" + p;\n                            }',
        ),
    ],
    "scripts/siri_daemon.py": [
        ('"""Play music or search on Spotify (playerctl or web), YouTube, or Apple Music."""', '"""Play music or search on Spotify (playerctl or web) or YouTube."""'),
        ('    elif "apple" in p:\n        open_url(f"https://music.apple.com/us/search?term={encoded_q}")\n        return f"Searching {q} on Apple Music."\n', '    elif "apple" in p:\n        open_url(f"https://www.youtube.com/results?search_query={encoded_q}")\n        return f"Searching {q} on YouTube (Apple Music no disponible)."\n'),
    ],
    "components/WindowBar.qml": [
        (
            'Binding { target: root.hub; property: "winBarWantsGeo"; value: root.enabled; when: root.hub !== null }',
            '// winBarWantsGeo no existe en hub: se quitó el Binding que generaba el WARN.',
        ),
        (
            "readonly property bool enabled: bar ? bar.windowBar : true",
            "readonly property bool enabled: bar && bar.windowBar !== undefined ? bar.windowBar : false",
        ),
        (
            "readonly property bool showTitle: bar ? bar.windowBarTitle : true",
            "readonly property bool showTitle: bar && bar.windowBarTitle !== undefined ? bar.windowBarTitle : false",
        ),
        (
            "readonly property bool alwaysSymbols: bar ? bar.tlAlwaysSymbols : false",
            "readonly property bool alwaysSymbols: bar && bar.tlAlwaysSymbols !== undefined ? bar.tlAlwaysSymbols : false",
        ),
        (
            "readonly property bool colorOnHover: bar ? bar.tlColorOnHover : false",
            "readonly property bool colorOnHover: bar && bar.tlColorOnHover !== undefined ? bar.tlColorOnHover : false",
        ),
    ],
    "apps/Installer.qml": [
        (
            'material: root.bar ? root.bar.material : "liquid"',
            'material: root.bar && root.bar.material ? root.bar.material : "liquid"',
        ),
        (
            '        installProc.command = ["sh", "-c", "pkexec pacman \\"$@\\" 2>&1; echo \\"[exit $?]\\"", "sh"].concat(args);',
            '        // Nunca pacman directo: Menú de dependencias inerte; actualizaciones sólo vía envoltorios protegidos.\n        installProc.command = ["sh", "-c", "\\"$@\\" 2>&1; echo \\"[exit $?]\\"", "sh"].concat(args);',
        ),
        (
            '    function install() { if (plan && toInstall > 0) runPacman(["-S", "--needed", "--noconfirm"].concat(plan.repo)); }',
            '    function install() { if (plan && toInstall > 0) runShell27([Quickshell.env("HOME") + "/.local/bin/shell27-install", "--deps-only", "--yes"]); }',
        ),
        (
            '    function updateSystem() { runPacman(["-Syu", "--noconfirm"]); }',
            '    function updateSystem() { runShell27([Quickshell.env("HOME") + "/.local/bin/shell27-update", "--yes"]); }',
        ),
        (
            '    function runPacman(args) {',
            '    function runShell27(args) {',
        ),
    ],
    "modules/TypeToSiri.qml": [
        (
            "function isVoiceStatusPrompt(text: string) {",
            "function isVoiceStatusPrompt(text: string): bool {",
        ),
        (
            "transform: Translate { y: parent.cascadeOffset }",
            "transform: Translate { y: (parent.cascadeOffset || 0) }",
        ),
    ],
    "panels/MacDock.qml": [
        # Ajustes → General debe encontrarse al buscar "actualizaciones"/"update".
        (
            'keys: "language shell enable disable dock menu bar panel show hide off on" },',
            'keys: "language shell enable disable dock menu bar panel show hide off on update updates software actualizaciones buscar version check" },',
        ),
        # shell27: capturas vivas OFF de forma permanente (aligera Spotlight y el
        # glass). El Liquid Glass, el blur y el dock siguen igual; sólo se ignoran
        # las previews vivas guardadas en macdock/settings.json.
        (
            '    property bool windowCapture: true    // live window capture for those previews (off: the cells show the app icon, nothing is captured). Liquid Glass is not affected',
            '    property bool windowCapture: false   // shell27: capturas vivas off; Liquid Glass, blur y dock intactos',
        ),
        (
            '                    "showTrash", "showLabels", "showIndicators", "bounceOnLaunch", "showThumbs", "windowCapture", "glassLive",',
            '                    "showTrash", "showLabels", "showIndicators", "bounceOnLaunch", "showThumbs", "glassLive",',
        ),
        # Software Update: el subtitle muestra el perfil y el botón aplica
        # shell27-syu en vez de abrir sólo el navegador.
        (
            '                                  : ""\n'
            '                        Row {',
            '                                  : (root.bar && root.bar.updateProfile ? root.bar.updateProfile : "")\n'
            '                        Row {',
        ),
        (
            '                                visible: root.bar && root.bar.updateState === "available"\n'
            '                                text: I18n.tr("Update")\n'
            '                                onClicked: { if (root.bar) root.bar.openUpdateLink(); }',
            '                                visible: root.bar && root.bar.updateState !== ""\n'
            '                                         && (root.bar.updateState === "available" || !root.bar.updateProfileOk)\n'
            '                                text: I18n.tr("Update")\n'
            '                                onClicked: { if (root.bar) root.bar.applyUpdate(); }\n'
            '                            }\n'
            '                            SButton {\n'
            '                                t: pal\n'
            '                                visible: root.bar && root.bar.updateState === "available"\n'
            '                                text: "Web"\n'
            '                                onClicked: { if (root.bar) root.bar.openUpdateLink(); }',
        ),
        (
            r'''            var sel = 'window = "title:^(' + title + ')$"';''',
            r'''            var sel = 'window = "title:^(' + String(title).replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\\/g, "\\\\").replace(/"/g, '\\"') + ')$"';''',
        ),
        (
            r'''                var sel = 'window = "title:^(' + prefsWindow.title + ')$"';''',
            r'''                var sel = 'window = "title:^(' + String(prefsWindow.title).replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\\/g, "\\\\").replace(/"/g, '\\"') + ')$"';''',
        ),
    ],
    "panels/MacBar.qml": [
        # shell27: blur propio del Spotlight 15*7 -> 7*3 (un solo pase suave).
        # Afecta sólo al buscador; el glass del panel, los fondos, los iconos y
        # el pop de apertura siguen igual.
        (
            '                    blur: 7                                 // shell27: blur propio de Spotlight, ligero (7*3)\n'
            '                    blurMul: 3.0                   // shell27: un solo pase suave; glass y pop intactos',
            '                    blur: 7                                 // shell27: blur propio de Spotlight, ligero (7*3)\n'
            '                    blurMul: 3.0                   // shell27: un solo pase suave; glass y pop intactos',
        ),
        (
            '                    blur: 9                                 // shell27: blur propio de Spotlight, más ligero\n'
            '                    blurMul: 4.0                   // shell27: un solo pase suave; glass y pop intactos',
            '                    blur: 7                                 // shell27: blur propio de Spotlight, ligero (7*3)\n'
            '                    blurMul: 3.0                   // shell27: un solo pase suave; glass y pop intactos',
        ),
        # shell27: quitar el screencopy (grim) cada 700 ms mientras Spotlight
        # está abierto. Medir el color del fondo en vivo obligaba a capturar la
        # pantalla一直没有停下; el contraste del texto se queda fijo (auto).
        (
            '            Timer { interval: 700; repeat: true; running: root.autoContrast && ui.pop !== "" && ui.toastScreen; onTriggered: spotWin.measureLive() }',
            '            Timer { interval: 700; repeat: true; running: false; onTriggered: spotWin.measureLive() } // shell27: sin screencopy en Spotlight',
        ),
        # Software Update: mostrar el perfil shell27 completo y aplicar la
        # actualización segura desde una terminal visible (shell27-syu).
        (
            '    property string updateVersion: ""          // the new version, e.g. "1.2.0"\n'
            '    property bool updateDialogOpen: false',
            '    property string updateVersion: ""          // the new version, e.g. "1.2.0"\n'
            '    property string updateProfile: ""          // doctor, quickshell, shim, Bluetooth y EQ del perfil shell27\n'
            '    property bool updateProfileOk: false\n'
            '    property bool updateDialogOpen: false',
        ),
        (
            '                if (o.url) root.updateUrl = String(o.url);',
            '                if (o.url) root.updateUrl = String(o.url);\n'
            '                root.updateProfile = String(o.profile || "");\n'
            '                root.updateProfileOk = o.profile_ok === true;',
        ),
        (
            '    function openUpdateLink() { Quickshell.execDetached(["xdg-open", updateUrl]); }',
            '    function openUpdateLink() { Quickshell.execDetached(["xdg-open", updateUrl]); }\n'
            '    // Aplica TODO el perfil protegido en una terminal visible (pide contraseña si hace falta).\n'
            '    function applyUpdate() {\n'
            '        var home = Quickshell.env("HOME");\n'
            '        var cmd = home + "/.local/bin/shell27-syu; echo; printf \'Pulsa Enter para cerrar...\'; read _";\n'
            '        Quickshell.execDetached(["kitty", "-e", "bash", "-lc", cmd]);\n'
            '    }',
        ),
        (
            '                                                        onClicked: { ui.pop = ""; root.launchApp(cell.e); }',
            '                                                        onClicked: { ui.pop = ""; if (typeof root !== "undefined" && root) root.launchApp(cell.e); }',
        ),
        (
            'running: root.barEnabled && (root.barWidgetEnabled("cpuRam") || ui.pop === "sys")',
            'running: root.barEnabled && root.barWidgetEnabled("cpuRam")',
        ),
        (
            "                                    onClicked: { root.notifActivate(toast.nid); toast.dismiss(); }",
            "                                    onClicked: { root.notifActivate(toast.nid); if (typeof toast.dismiss === 'function') toast.dismiss(); else root.notifToastRemove(toast.nid); }",
        ),
        (
            "                                    x: toast.width - width + slide\n"
            "                                    backdrop: ui.glassSrc\n"
            "                                    shaderUrl: root.glassShaderUrl\n"
            "                                    liquid: root.liquidActive",
            "                                    x: toast.width - width + slide\n"
            "                                    backdrop: null  // sin captura en el toast: evita wl_display inválido al descartarlo\n"
            "                                    shaderUrl: root.glassShaderUrl\n"
            "                                    liquid: false  // fallback sólido; barra y menús conservan su glass",
        ),
        (
            '    // "<name>-Light.ext" ↔ "<name>-Dark.ext" in the same folder (from the folder scan)\n'
            "    function wpPairOf(path) {\n"
            '        var m = /^(.*[-_ ])(light|dark)(\\.[a-z0-9]+)$/i.exec(path || "");\n'
            "        if (!m) return null;\n"
            '        var other = m[2].toLowerCase() === "light" ? "Dark" : "Light", list = root.wpDirList, cand = null;\n'
            "        for (var i = 0; i < list.length; i++) {\n"
            '            var mm = /^(.*[-_ ])(light|dark)(\\.[a-z0-9]+)$/i.exec(list[i]);\n'
            '            if (mm && mm[1] === m[1] && mm[2].toLowerCase() === other.toLowerCase()) { cand = list[i]; break; }\n'
            "        }\n"
            "        if (!cand) return null;\n"
            '        return m[2].toLowerCase() === "light" ? { light: path, dark: cand } : { light: cand, dark: path };\n'
            "    }",
            '    // "<name>-Light[-suffix].ext" ↔ "<name>-Dark[-suffix].ext" (Day/Night también) en la misma carpeta.\n'
            "    function wpModeOfName(p) {\n"
            '        var m = /^(.*[-_ ])(light|dark|day|night)([-_ ][a-z0-9]+)?(\\.[a-z0-9]+)$/i.exec(p || "");\n'
            "        if (!m) return null;\n"
            '        var mode = m[2].toLowerCase();\n'
            '        if (mode === "day") mode = "light";\n'
            '        if (mode === "night") mode = "dark";\n'
            '        return { base: m[1], mode: mode, suffix: (m[3] || "").toLowerCase(), ext: m[4].toLowerCase() };\n'
            "    }\n"
            "    function wpPairOf(path) {\n"
            "        var a = root.wpModeOfName(path);\n"
            "        if (!a) return null;\n"
            '        var other = a.mode === "light" ? "dark" : "light", list = root.wpDirList, cand = null;\n'
            "        for (var i = 0; i < list.length; i++) {\n"
            "            var b = root.wpModeOfName(list[i]);\n"
            '            if (b && b.base.toLowerCase() === a.base.toLowerCase() && b.mode === other && b.suffix === a.suffix && b.ext === a.ext) { cand = list[i]; break; }\n'
            "        }\n"
            "        if (!cand) return null;\n"
            '        return a.mode === "light" ? { light: path, dark: cand } : { light: cand, dark: path };\n'
            "    }",
        ),
        (
            '        if (commit) Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", darkMode ? "prefer-dark" : "prefer-light"]);',
            '        if (commit) {\n'
            '            Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", darkMode ? "prefer-dark" : "prefer-light"]);\n'
            '            // El tema GTK sigue al modo; los iconos se quedan MacOS-Like-Dark.\n'
            '            Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/shell27-gtk-sync.sh", darkMode ? "dark" : "light"]);\n'
            '        }',
        ),
        ('                            paused: root.gaming || root.screenCovered[win.modelData.name] === true', '                            paused: root.gaming || (root.hub && root.hub.ecoMode) || root.screenCovered[win.modelData.name] === true'),
        ('id: spotBackdrop\n                    active: root.liquidActive          // stays loaded (warm) so the window opens on ready-made frames\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return !root.gaming; });\n', 'id: spotBackdrop\n                    active: root.liquidActive && (ui.pop === "spot" || spot.vis > 0)\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return !root.gaming; });\n'),
        ('id: swBackdrop\n                    active: root.liquidActive          // stays loaded (warm) so the window opens on ready-made frames\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return swWin.visible; });\n', 'id: swBackdrop\n                    active: root.liquidActive && ((root.swOpen && ui.toastScreen) || swPanel.opacity > 0)\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return swWin.visible; });\n'),
        ('id: wpBackdrop\n                    active: root.liquidActive          // stays loaded (warm) so the window opens on ready-made frames\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return wpWin.visible; });\n', 'id: wpBackdrop\n                    active: root.liquidActive && ((root.wpOpen && ui.toastScreen) || wpPanel.opacity > 0)\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return wpWin.visible; });\n'),
        ('id: osdBackdrop\n                    active: root.liquidActive\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return osdWin.visible; });\n', 'id: osdBackdrop\n                    active: root.liquidActive && osdWin.shown\n                    sourceComponent: backdropComp\n                    onLoaded: { item.hostShown = Qt.binding(function () { return osdWin.visible; });\n'),
        (
            '                + "if ! bluetoothctl info \\"$d\\" 2>/dev/null </dev/null | grep -qE \'Paired: yes|Bonded: yes\'; then "',
            '                + "bluetoothctl pairable on >/dev/null 2>&1 </dev/null; "\n'
            '                + "if ! bluetoothctl info \\"$d\\" 2>/dev/null </dev/null | grep -qE \'Paired: yes|Bonded: yes\'; then "',
        ),
    ],
    "apps/AboutApp.qml": [
        (
            r'''                var sel = 'window = "title:^(' + win.title + ')$"';''',
            r'''                var sel = 'window = "title:^(' + String(win.title).replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\\/g, "\\\\").replace(/"/g, '\\"') + ')$"';''',
        ),
    ],
    "apps/SiriAppContent.qml": [
        (
            r'''    function windowSelector() { return 'window = "title:^(' + win.title + ')$"'; }''',
            r'''    function windowSelector() {
        var t = String(win.title).replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\\/g, "\\\\").replace(/"/g, '\\"');
        return 'window = "title:^(' + t + ')$"';
    }''',
        ),
        (
            'onHoveredChanged: if (hovered) messageTooltip.show(copyButton, copyButton.copied ? "Copied" : "Copy")',
            'onHoveredChanged: if (hovered && typeof messageTooltip !== "undefined") messageTooltip.show(copyButton, copyButton.copied ? "Copied" : "Copy")',
        ),
        (
            '                                        messageTooltip.show(copyButton, "Copied");',
            '                                        if (typeof messageTooltip !== "undefined") messageTooltip.show(copyButton, "Copied");',
        ),
    ],
    "modules/AppleIntelligenceSettings.qml": [
        (
            "    property bool wakeWordEnabled: true\n",
            "    // El usuario no quiere control por voz: el daemon no se inicia solo.\n"
            "    property bool wakeWordEnabled: false\n",
        ),
    ],
    "modules/SiriEdgeGlow.qml": [
        (
            "    MediaPlayer {\n"
            '        id: activationSound\n'
            '        source: Qt.resolvedUrl("appleaiintelligence_activation_sound.mp3")\n'
            '        audioOutput: AudioOutput { volume: 1.0 }\n'
            "    }\n"
            "\n"
            "    MediaPlayer {\n"
            '        id: deactivationSound\n'
            '        source: Qt.resolvedUrl("appleaiintelligence_deactivation_sound.wav")\n'
            '        audioOutput: AudioOutput { volume: 1.0 }\n'
            "    }",
            "    // Los sonidos de Siri se cargan sólo cuando se usan por primera vez:\n"
            "    // FFmpeg no sondea VDPAU al arrancar y el shell no decodifica dos archivos ociosos.\n"
            "    property bool siriSoundsReady: false\n"
            "    function ensureSiriSounds() {\n"
            "        if (siriSoundsReady) return;\n"
            '        activationSound.source = Qt.resolvedUrl("appleaiintelligence_activation_sound.mp3")\n'
            '        deactivationSound.source = Qt.resolvedUrl("appleaiintelligence_deactivation_sound.wav")\n'
            "        siriSoundsReady = true;\n"
            "    }\n"
            "\n"
            "    MediaPlayer {\n"
            '        id: activationSound\n'
            '        audioOutput: AudioOutput { volume: 1.0 }\n'
            "    }\n"
            "\n"
            "    MediaPlayer {\n"
            '        id: deactivationSound\n'
            '        audioOutput: AudioOutput { volume: 1.0 }\n'
            "    }",
        ),
        (
            "        if (active) {\n            activationSound.stop();",
            "        if (active) {\n            ensureSiriSounds();\n            activationSound.stop();",
        ),
        (
            "        } else {\n            deactivationSound.stop();",
            "        } else {\n            ensureSiriSounds();\n            deactivationSound.stop();",
        ),
    ],
    "widgets/BatteryWidget.qml": [
        (
            "                property real shadowAmt: 1\n                property real rimTint: 1\n",
            "                property real shadowAmt: 1\n"
            "                property real flatInner: 0  // valor por defecto del shader: no cambia el aspecto\n"
            "                property real rimTint: 1\n"
            "                property real ringW: 0\n",
        ),
    ],
    "widgets/SystemMonitorWidget.qml": [
        (
            "                property real shadowAmt: 1\n                property real rimTint: 1\n",
            "                property real shadowAmt: 1\n"
            "                property real flatInner: 0  // valor por defecto del shader: no cambia el aspecto\n"
            "                property real rimTint: 1\n"
            "                property real ringW: 0\n",
        ),
    ],
    "widgets/StocksWidget.qml": [
        ('var min = Math.min.apply(null, pts);\n                var max = Math.max.apply(null, pts);\n                var range = (max - min) || 1;\n\n                var strokeCol = isUp ? "#34C759" : "#FF3B30";\n                var fillCol = isUp ? "rgba(52, 199, 89, 0.18)" : "rgba(255, 59, 48, 0.18)";\n\n                ctx.beginPath();\n                for (var i = 0; i < pts.length; i++) {\n                    var x = (i / (pts.length - 1)) * W;\n                    var y = H - ((pts[i] - min) / range) * (H - 8) - 4;\n                    if (i === 0) ctx.moveTo(x, y);\n                    else ctx.lineTo(x, y);\n                }\n\n                // Line stroke\n                ctx.lineWidth = 2.2;\n                ctx.strokeStyle = strokeCol;\n                ctx.stroke();\n\n                // Fill gradient under curve\n                ctx.lineTo(W, H);\n                ctx.lineTo(0, H);\n                ctx.closePath();\n                ctx.fillStyle = fillCol;\n                ctx.fill();', ""),
        ('var min = Math.min.apply(null, pts);\n                            var max = Math.max.apply(null, pts);\n                            var range = (max - min) || 1;\n\n                            var strokeCol = isUp ? "#34C759" : "#FF3B30";\n                            var fillCol = isUp ? "rgba(52, 199, 89, 0.15)" : "rgba(255, 59, 48, 0.15)";\n\n                            ctx.beginPath();\n                            for (var i = 0; i < pts.length; i++) {\n                                var x = (i / (pts.length - 1)) * W;\n                                var y = H - ((pts[i] - min) / range) * (H - 10) - 5;\n                                if (i === 0) ctx.moveTo(x, y);\n                                else ctx.lineTo(x, y);\n                            }\n\n                            ctx.lineWidth = 2.4;\n                            ctx.strokeStyle = strokeCol;\n                            ctx.stroke();\n\n                            ctx.lineTo(W, H);\n                            ctx.lineTo(0, H);\n                            ctx.closePath();\n                            ctx.fillStyle = fillCol;\n                            ctx.fill();', ""),
    ],
    "widgets/ScreenTimeWidget.qml": [
        (
            '            ctx.font = (10 * w.s) + "px " + w.fam;',
            '            ctx.font = (10 * w.s) + \'px "\' + String(w.fam).replace(/"/g, "") + \'", sans-serif\';',
        ),
    ],
    "shell.qml": [
        ('        property bool widgetsWantWallpaper: false', '        property bool widgetsWantWallpaper: false\n\n        // Eco/foco: pausa las capturas live del glass sin tocar tema, blur ni magnificación.\n        property bool ecoMode: false\n        readonly property string ecoScript: Quickshell.env("HOME") + "/.config/hypr-shell27/scripts/shell27-eco.sh"\n        onEcoModeChanged: Quickshell.execDetached([sharedHub.ecoScript, ecoMode ? "on" : "off"])'),
        ('        readonly property bool glassHold: capturePause || storm || preClose || macBar.gaming', '        readonly property bool glassHold: capturePause || storm || preClose || macBar.gaming || sharedHub.ecoMode'),
        ('        readonly property bool barHold: capturePause || storm || preClose || macBar.gaming', '        readonly property bool barHold: capturePause || storm || preClose || macBar.gaming || sharedHub.ecoMode'),
        ('    // qs -c <config> ipc call glass captures false   (true to switch window previews back on)', '    // qs -c shell27 ipc call eco toggle | on | off\n    IpcHandler {\n        target: "eco"\n        function toggle(): void { sharedHub.ecoMode = !sharedHub.ecoMode; }\n        function on(): void { sharedHub.ecoMode = true; }\n        function off(): void { sharedHub.ecoMode = false; }\n    }\n    // qs -c shell27 ipc call goldberg on\n    // qs -c shell27 ipc call goldberg restore <bar> <dock> <spotlight> <cc> <notifs> <dnd> <screenshot> <widgets>\n    IpcHandler {\n        target: "goldberg"\n        function on(): void {\n            macBar.barEnabled = false;\n            macBar.spotlightEnabled = false;\n            macBar.ccEnabled = false;\n            macBar.notificationsEnabled = false;\n            macBar.notifDnd = true;\n            macDock.dockEnabled = false;\n            macDock.desktopWidgetsVisible = false;\n        }\n        function restore(bar: bool, dock: bool, spotlight: bool, cc: bool, notifs: bool, dnd: bool, screenshot: bool, widgets: bool): void {\n            macBar.barEnabled = bar;\n            macBar.spotlightEnabled = spotlight;\n            macBar.ccEnabled = cc;\n            macBar.notificationsEnabled = notifs;\n            macBar.notifDnd = dnd;\n            macBar.screenshotNotify = screenshot;\n            macDock.dockEnabled = dock;\n            macDock.desktopWidgetsVisible = widgets;\n        }\n    }\n    // qs -c shell27 ipc call glass captures false   (true to switch window previews back on)'),
    ],
    "panels/MacWidgets.qml": [
        ('        if (hub.bar.gaming) return true;', '        if ((hub && hub.ecoMode) || hub.bar.gaming) return true;'),
    ],
    "assets/mac-earbuds-ctl": [
        (
            'UNIX_SOCK_PATH = os.path.join(RUNTIME_DIR, "shell27-earbuds.sock")',
            '''UNIX_SOCK_PATH = os.path.join(RUNTIME_DIR, "shell27-earbuds.sock")
EQ_CTL_CANDIDATES = [
    os.path.expanduser("~/.local/bin/shell27-eq-ctl"),
    os.path.expanduser("~/.local/share/shell27-custom/shell27-eq-ctl"),
]''',
        ),
        (
            "def dispatch_hardware_cmd(st: dict, kind: str, val):",
            '''def apply_software_eq(preset):
    """Aplica el preset al audio real (PipeWire), con o sin audífonos Samsung."""
    for ctl in EQ_CTL_CANDIDATES:
        if not os.access(ctl, os.X_OK):
            continue
        try:
            r = subprocess.run([ctl, "set", preset], stdout=subprocess.PIPE,
                               stderr=subprocess.DEVNULL, text=True, timeout=30)
            if r.returncode == 0:
                return True
            sys.stderr.write(f"[eq] {ctl}: {r.stdout.strip()}\\n")
        except Exception as e:
            sys.stderr.write(f"[eq] {ctl}: {e}\\n")
    return False


def sync_spatial_state(st):
    """UI y JSON deben coincidir con el pipeline real de 360°."""
    running = is_spatial_running()
    if bool(st.get("spatial360", False)) != running:
        st["spatial360"] = running
        save_state(st)
    return running


def dispatch_hardware_cmd(st: dict, kind: str, val):''',
        ),
        (
            '''    bat = get_earbuds_battery(active_dev["battery"] if active_dev else None, st)
    spatial_on = is_spatial_running()''',
            '''    bat = get_earbuds_battery(active_dev["battery"] if active_dev else None, st)
    spatial_on = sync_spatial_state(st)''',
        ),
        (
            '''    elif cmd == "set-eq" and len(sys.argv) > 2:
        preset = sys.argv[2]
        st["eqPreset"] = preset
        save_state(st)
        dispatch_hardware_cmd(st, "eq", preset)
        print(json.dumps({"ok": True, "eqPreset": preset}))''',
            '''    elif cmd == "set-eq" and len(sys.argv) > 2:
        preset = sys.argv[2]
        st["eqPreset"] = preset
        save_state(st)
        dispatch_hardware_cmd(st, "eq", preset)   # SPP/GalaxyBudsClient si hay buds
        software_ok = apply_software_eq(preset)   # EQ real: altavoces o cualquier audífono
        print(json.dumps({"ok": True, "eqPreset": preset, "softwareEq": software_ok}))''',
        ),
        (
            '''                                if new_eq and st.get("eqPreset") != new_eq:
                                    st["eqPreset"] = new_eq
                                    state_changed = True''',
            '''                                if new_eq and st.get("eqPreset") != new_eq:
                                    st["eqPreset"] = new_eq
                                    state_changed = True
                                    apply_software_eq(new_eq)  # gesto físico -> EQ real''',
        ),
        (
            '''        set_spatial_360(target)
        st["spatial360"] = target
        save_state(st)
        print(json.dumps({"ok": True, "spatial360": target}))''',
            '''        set_spatial_360(target)
        target = sync_spatial_state(st)  # refleja el estado real del pipeline
        print(json.dumps({"ok": True, "spatial360": target}))''',
        ),
    ],
    "apps/AirDrop.qml": [
        (
            "        onExited: {\n"
            "            var i = root.peerIndex(root.sendingTo);\n"
            '            if (exitCode !== 0 && i >= 0 && root.peers[i].state === "sending")\n',
            "        onExited: function(exitCode) {\n"
            "            var i = root.peerIndex(root.sendingTo);\n"
            '            if (exitCode !== 0 && i >= 0 && root.peers[i].state === "sending")\n',
        ),
    ],
}

problems = 0
for rel, replacements in PATCHES.items():
    path = ROOT / rel
    if not path.exists():
        print(f"  ! no encontrado {rel} (versión cambiada?)", file=sys.stderr)
        problems += 1
        continue
    text = path.read_text()
    backup = ORIG / rel
    if not backup.exists():
        backup.parent.mkdir(parents=True, exist_ok=True)
        backup.write_text(text)
    changed = False
    for old, new in replacements:
        # Dos casos distintos:
        #  - old sigue dentro de new (parches que envuelven una línea): comprobar
        #    new completo, o una segunda pasada duplicaría el bloque.
        #  - old desaparece al reemplazar (lo habitual): basta con que old esté
        #    presente. Mirar new no sirve, porque ese texto ya abunda en el archivo
        #    (p. ej. "anchors.left: parent.left" aparece 38 veces en FinderApp).
        if old in new:
            if new in text:
                continue  # ya aplicado
            if old not in text:
                print(f"  ! patrón no encontrado en {rel}: {old[:70]}", file=sys.stderr)
                problems += 1
                continue
        else:
            if old not in text:
                if new in text:
                    continue  # ya aplicado
                print(f"  ! patrón no encontrado en {rel}: {old[:70]}", file=sys.stderr)
                problems += 1
                continue
        text = text.replace(old, new)
        changed = True
    if changed:
        path.write_text(text)
        print(f"  ✓ parcheado {rel}")

if problems:
    print(f"  ! {problems} patrón(es) necesitan revisión (puede que upstream ya lo haya corregido)")
    sys.exit(0)  # no bloquear la restauración por un cambio de versión
print("  ✓ warnings QML corregidos")
