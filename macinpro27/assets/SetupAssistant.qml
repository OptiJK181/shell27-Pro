import QtQuick
import "../components"
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// MacInPro27 — asistente de primer arranque, hecho en Mexicali.
// Rápido, interactivo y opcional: muestra el estado real del perfil, deja elegir
// lo seguro y nunca instala nada ni mueve el fondo del usuario.
Scope {
    id: root
    property var hub: null
    readonly property var bar: hub ? hub.bar : null
    readonly property var dock: hub ? hub.dock : null

    property bool completed: false
    property bool checked: false
    property bool welcomeUpdate: false
    property bool appearancePreviewChanged: false
    property bool flagLoaded: false
    property string updateVersion: ""
    property int step: 0
    property var initial: ({})
    property var changed: []

    readonly property string completionPath: Quickshell.env("HOME") + "/.config/macinpro27/is-welcome-or-not.json"
    readonly property string legacyCompletionPath: Quickshell.env("HOME") + "/.config/macinpro27/.setup-completed"
    readonly property var steps: ["Bienvenida", "Apariencia", "Barra", "Dock", "Sonido", "Atajos y Siri", "Resumen"]
    readonly property string fontName: root.bar ? root.bar.fontFamily : "Open Runde"
    readonly property bool dark: !root.bar || root.bar.darkMode
    readonly property color ink: dark ? "#F5F5F7" : "#1D1D1F"
    readonly property color subInk: dark ? Qt.rgba(1, 1, 1, 0.62) : Qt.rgba(0, 0, 0, 0.58)
    readonly property color card: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)
    readonly property color accent: root.bar ? root.bar.accent : "#0a84ff"

    function mark(k) {
        if (root.changed.indexOf(k) < 0) root.changed.push(k);
    }

    function setAppearance(mode) {
        if (["light", "dark", "auto"].indexOf(mode) < 0) return;
        if (bar && bar.appearanceMode === mode) return;
        if (bar && bar.setAppearance) {
            bar.setAppearance(mode, false);
            appearancePreviewChanged = true;
        } else if (dock && dock.setAppearance) dock.setAppearance(mode);
        else if (bar) {
            bar.appearanceMode = mode;
            bar.darkMode = mode === "auto" ? bar.autoIsDark() : mode === "dark";
        }
        mark("appearanceMode");
    }

    // dock.setLook writes both the Dock and the Menu Bar; fall back to direct writes.
    function setLook(k, v) {
        mark(k);
        if (dock && dock.setLook) dock.setLook(k, v);
        else {
            if (bar) bar[k] = v;
            if (dock) dock[k] = v;
        }
    }

    function setBar(k, v) {
        mark(k);
        if (bar) bar[k] = v;
    }

    function setBlend(v) {
        mark("glassBlur");
        mark("glassLiquid");
        var b = Math.max(0, Math.min(1, Number(v)));
        if (dock && dock.setGlassBlend) dock.setGlassBlend(b);
        else {
            setLook("glassBlur", Math.round(2 + b * 38));
            setLook("glassLiquid", Math.round((2.3 - b * 1.65) * 100) / 100);
        }
    }

    function captureInitial() {
        root.initial = {
            appearanceMode: bar ? bar.appearanceMode : "dark",
            accent: bar ? bar.accent : "#0a84ff",
            barStyle: bar ? bar.barStyle : "liquid",
            barGlass: bar ? bar.barGlass : true,
            barHeight: bar ? bar.barHeight : 28,
            glassBlur: dock ? dock.glassBlur : 18,
            glassLiquid: dock ? dock.glassLiquid : 1.59,
            use24h: bar ? bar.use24h : true,
            showDate: bar ? bar.showDate : true,
            showSeconds: bar ? bar.showSeconds : false,
            iconSize: dock ? dock.iconSize : 42,
            magnification: dock ? dock.magnification : 1.7,
            magnificationEnabled: dock ? dock.magnificationEnabled : true,
            spacing: dock ? dock.spacing : 6,
            hideMode: dock ? dock.hideMode : "smart",
            showLabels: dock ? dock.showLabels : true,
            showIndicators: dock ? dock.showIndicators : true,
            uiSounds: bar ? bar.uiSounds : true
        };
        root.changed = [];
    }

    function restoreInitial() {
        var i = root.initial;
        if (!i || !Object.keys(i).length) return;
        if (bar && bar.appearanceMode !== i.appearanceMode) {
            bar.setAppearance(i.appearanceMode);
            appearancePreviewChanged = false;
        }
        ["accent", "barStyle", "barGlass", "barHeight", "use24h", "showDate", "showSeconds", "uiSounds"].forEach(function (k) {
            if (bar && bar[k] !== i[k]) bar[k] = i[k];
        });
        ["iconSize", "magnification", "magnificationEnabled", "spacing", "hideMode", "showLabels", "showIndicators"].forEach(function (k) {
            if (dock && dock[k] !== i[k]) dock[k] = i[k];
        });
        if (dock && dock.setGlassBlend) dock.setGlassBlend(Math.max(0, Math.min(1, (i.glassBlur - 2) / 38)));
        root.changed = [];
    }

    function registerWelcomeRule(force) {
        var rule = 'hl.window_rule({ name = "macinpro27-welcome-float", match = { title = "^(Hola, MacInPro27|MacInPro27 Update)$" }, float = true, center = true, border_size = 0 })';
        Quickshell.execDetached(["hyprctl", "eval", force ? ("macinpro27_welcome_rule = " + rule) : ("macinpro27_welcome_rule = macinpro27_welcome_rule or " + rule)]);
    }

    function open() {
        if (win.visible) return;
        welcomeUpdate = false;
        appearancePreviewChanged = false;
        step = 0;
        captureInitial();
        win.visible = true;
        win.raise();
        win.requestActivate();
    }

    function finish() {
        if (appearancePreviewChanged && bar) bar.setAppearance(bar.appearanceMode);
        appearancePreviewChanged = false;
        completed = true;
        welcomeUpdate = false;
        win.visible = false;
        saveCompletion(true);
    }

    function saveCompletion(isCompleted) {
        completionWriter.command = [
            "python3", "-c",
            "import json,os,sys\np=sys.argv[1]\nt=p+'.tmp'\nos.makedirs(os.path.dirname(p),exist_ok=True)\nf=open(t,'w',encoding='utf-8')\njson.dump({'on':sys.argv[2]},f)\nf.write('\\n')\nf.close()\nos.replace(t,p)",
            completionPath, isCompleted ? "true" : "false"
        ];
        completionWriter.running = true;
    }

    function showUpdate(version) {
        welcomeUpdate = true;
        appearancePreviewChanged = false;
        updateVersion = version || "new version";
        step = 0;
        captureInitial();
        win.visible = true;
        win.raise();
        win.requestActivate();
    }

    // FileView is the reliable first-run trigger; the Process below keeps the
    // legacy .setup-completed path readable without ever touching hyprland.lua.
    FileView {
        id: flagView
        path: root.completionPath
        printErrors: false
        onLoaded: {
            var done = false;
            try {
                var d = JSON.parse(text());
                done = d.on === true || d.on === "true" || d.no === "yeah";
            } catch (e) { done = false; }
            root.flagLoaded = true;
            root.completed = done;
            root.checked = true;
            if (!done && !win.visible) Qt.callLater(root.open);
        }
        onLoadFailed: root.flagLoaded = true
    }
    Process {
        id: completionCheck
        command: [
            "python3", "-c",
            "import json,sys\ntry:\n d=json.load(open(sys.argv[1],encoding='utf-8'))\nexcept FileNotFoundError:\n try:\n  old=open(sys.argv[2],encoding='utf-8').read().strip()=='completed'\n except Exception:\n  old=False\n sys.exit(0 if old else 1)\nexcept Exception:\n sys.exit(1)\nsys.exit(0 if d.get('on') in (True,'true') or d.get('no')=='yeah' else 1)",
            root.completionPath, root.legacyCompletionPath
        ]
        onExited: code => {
            var done = code === 0;
            if (root.flagLoaded && !done) return;
            root.completed = done;
            root.checked = true;
            if (done) root.saveCompletion(true);
            else if (!win.visible) Qt.callLater(root.open);
        }
    }
    Process {
        id: completionWriter
        running: false
        onExited: code => { if (code !== 0) console.warn("[Welcome] No se pudo guardar el estado del saludo"); }
    }
    Component.onCompleted: {
        root.registerWelcomeRule(false);
        completionCheck.running = true;
    }
    Timer { id: ruleReload; interval: 400; onTriggered: root.registerWelcomeRule(true) }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") ruleReload.restart(); }
    }
    IpcHandler {
        target: "welcome"
        function open() { root.open(); }
        function reset() { root.completed = false; root.saveCompletion(false); root.open(); }
        function update(version: string) { root.showUpdate(version); }
    }

    Window {
        id: win
        title: root.welcomeUpdate ? "MacInPro27 Update" : "Hola, MacInPro27"
        width: 640
        height: 700
        minimumWidth: 600
        minimumHeight: 640
        visible: false
        color: "transparent"
        flags: Qt.Window | Qt.FramelessWindowHint
        onClosing: close => { close.accepted = false; root.finish(); }

        Rectangle {
            anchors.fill: parent
            radius: 16
            color: root.dark ? "#202023" : "#F5F5F7"
            border.width: 1
            border.color: root.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.18)
            clip: true

            Image {
                anchors.fill: parent
                source: Qt.resolvedUrl("../assets/welcome-glass.svg")
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: 0.55
            }

            Item {
                id: titlebar
                anchors.top: parent.top
                width: parent.width
                height: 38
                z: 2
                Row {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Repeater {
                        model: [
                            { color: "#FF5F57", glyph: "×" },
                            { color: "#FEBC2E", glyph: "−" },
                            { color: "#28C840", glyph: "↗" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            width: 14
                            height: 14
                            radius: 7
                            color: modelData.color
                            Text {
                                anchors.centerIn: parent
                                text: modelData.glyph
                                color: Qt.rgba(0, 0, 0, 0.55)
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if (index === 0) root.finish();
                                    else if (index === 1) win.showMinimized();
                                    else win.visibility === Window.FullScreen ? win.showNormal() : win.showFullScreen();
                                }
                            }
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    text: win.title
                    color: root.subInk
                    font.family: root.fontName
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                MouseArea {
                    anchors.fill: parent
                    z: -1
                    onPressed: win.startSystemMove()
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: root.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.10)
                }
            }

            Flickable {
                id: flick
                anchors.top: titlebar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: footer.top
                anchors.margins: 24
                clip: true
                contentWidth: width
                contentHeight: contentCol.implicitHeight + 16
                flickableDirection: Flickable.VerticalFlick
                Column {
                    id: contentCol
                    width: flick.width
                    spacing: 12

                    Row {
                        spacing: 6
                        Repeater {
                            model: root.steps
                            delegate: Rectangle {
                                required property string modelData
                                required property int index
                                width: 34
                                height: 5
                                radius: 3
                                color: index === root.step ? root.accent : (index < root.step ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.45) : root.card)
                            }
                        }
                    }
                    Text {
                        text: root.welcomeUpdate ? "MacInPro27 Update" : root.steps[root.step]
                        color: root.ink
                        font.family: root.fontName
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                    }

                    // Paso 0 — bienvenida
                    Item {
                        width: contentCol.width
                        height: visible ? welcomeBody.implicitHeight : 0
                        visible: root.step === 0
                        Column {
                            id: welcomeBody
                            width: parent.width
                            spacing: 14
                            Text {
                                width: parent.width
                                text: root.welcomeUpdate
                                      ? "Actualizado a " + root.updateVersion + ". Tus ajustes, atajos y archivos siguen donde los dejaste."
                                      : "Tu escritorio propio, hecho en Mexicali. Siete pasos cortos para dejar la barra, el dock, el sonido y Siri a tu gusto."
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                wrapMode: Text.WordWrap
                                lineHeight: 1.3
                            }
                            Text {
                                width: parent.width
                                text: "Nada de instalaciones, permisos, red, reinicio ni cambio de fondo. Lo que elijas se guarda en ~/.config/macinpro27."
                                color: root.subInk
                                font.family: root.fontName
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    // Paso 1 — apariencia y acento
                    Item {
                        width: contentCol.width
                        height: visible ? lookBody.implicitHeight : 0
                        visible: root.step === 1
                        Column {
                            id: lookBody
                            width: parent.width
                            spacing: 12
                            Text {
                                text: "Apariencia"
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            Row {
                                spacing: 12
                                Repeater {
                                    model: [
                                        { mode: "light", label: "Claro" },
                                        { mode: "dark", label: "Oscuro" },
                                        { mode: "auto", label: "Auto" }
                                    ]
                                    delegate: ThemePreview {
                                        required property var modelData
                                        mode: modelData.mode
                                        label: modelData.label
                                        selected: root.bar ? root.bar.appearanceMode === mode : false
                                        accent: root.accent
                                        labelColor: root.ink
                                        fontFamily: root.fontName
                                        onChosen: root.setAppearance(modelData.mode)
                                    }
                                }
                            }
                            Text {
                                text: "Color de acento"
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            Row {
                                spacing: 10
                                Repeater {
                                    model: root.bar && root.bar.accentChoices ? root.bar.accentChoices : [
                                        { name: "Azul", c: "#0a84ff" }, { name: "Morado", c: "#bf5af2" },
                                        { name: "Rosa", c: "#ff375f" }, { name: "Naranja", c: "#ff9f0a" },
                                        { name: "Verde", c: "#30d158" }, { name: "Grafito", c: "#8e8e93" }
                                    ]
                                    delegate: Item {
                                        required property var modelData
                                        width: 26
                                        height: 26
                                        Rectangle {
                                            anchors.fill: parent
                                            radius: width / 2
                                            color: modelData.c
                                            border.width: root.bar && root.bar.accent === modelData.c ? 3 : 1
                                            border.color: root.dark ? "#F5F5F7" : "#1D1D1F"
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: root.setLook("accent", modelData.c)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Paso 2 — barra
                    Item {
                        width: contentCol.width
                        height: visible ? barBody.implicitHeight : 0
                        visible: root.step === 2
                        Column {
                            id: barBody
                            width: parent.width
                            spacing: 12
                            Text {
                                text: "Estilo de barra"
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            GlassSegmented {
                                model: ["Vidrio", "Blur"]
                                current: root.bar && root.bar.barStyle === "blur" ? 1 : 0
                                dark: root.dark
                                fontFamily: root.fontName
                                onPicked: i => root.setLook("barStyle", i === 0 ? "liquid" : "blur")
                            }
                            Row {
                                width: parent.width
                                spacing: 10
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Barra de vidrio"
                                    color: root.ink
                                    font.family: root.fontName
                                    font.pixelSize: 12
                                }
                                GlassSwitch {
                                    checked: root.bar ? root.bar.barGlass : true
                                    accentColor: root.accent
                                    dark: root.dark
                                    onToggled: v => root.setLook("barGlass", v)
                                }
                            }
                            GlassSlider {
                                width: parent.width
                                from: 24
                                to: 40
                                stepSize: 1
                                decimals: 0
                                leftLabel: "Alto de barra"
                                rightLabel: "28"
                                value: root.bar ? root.bar.barHeight : 28
                                fillColor: root.accent
                                fg: root.ink
                                dark: root.dark
                                fontFamily: root.fontName
                                onMoved: v => root.setBar("barHeight", Math.round(v))
                            }
                            GlassSlider {
                                width: parent.width
                                from: 0
                                to: 1
                                stepSize: 0.01
                                decimals: 2
                                leftLabel: "Más blur"
                                rightLabel: "Más vidrio"
                                value: Math.max(0, Math.min(1, ((root.dock ? root.dock.glassBlur : 18) - 2) / 38))
                                fillColor: root.accent
                                fg: root.ink
                                dark: root.dark
                                fontFamily: root.fontName
                                onMoved: v => root.setBlend(v)
                            }
                            Row {
                                width: parent.width
                                spacing: 10
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Reloj 24 h"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.bar ? root.bar.use24h : true; accentColor: root.accent; dark: root.dark; onToggled: v => root.setBar("use24h", v) }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Fecha"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.bar ? root.bar.showDate : true; accentColor: root.accent; dark: root.dark; onToggled: v => root.setBar("showDate", v) }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Segundos"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.bar ? root.bar.showSeconds : false; accentColor: root.accent; dark: root.dark; onToggled: v => root.setBar("showSeconds", v) }
                            }
                        }
                    }

                    // Paso 3 — dock
                    Item {
                        width: contentCol.width
                        height: visible ? dockBody.implicitHeight : 0
                        visible: root.step === 3
                        Column {
                            id: dockBody
                            width: parent.width
                            spacing: 12
                            GlassSlider {
                                width: parent.width
                                from: 32
                                to: 128
                                stepSize: 1
                                decimals: 0
                                leftLabel: "Tamaño de iconos"
                                rightLabel: "42"
                                value: root.dock ? root.dock.iconSize : 42
                                fillColor: root.accent
                                fg: root.ink
                                dark: root.dark
                                fontFamily: root.fontName
                                onMoved: v => root.setLook("iconSize", Math.round(v))
                            }
                            Row {
                                width: parent.width
                                spacing: 10
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Magnificación"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.dock ? root.dock.magnificationEnabled : true; accentColor: root.accent; dark: root.dark; onToggled: v => root.setLook("magnificationEnabled", v) }
                            }
                            GlassSlider {
                                width: parent.width
                                from: 1
                                to: 2.5
                                stepSize: 0.1
                                decimals: 1
                                leftLabel: "Efecto al pasar"
                                rightLabel: "1.7"
                                value: root.dock ? root.dock.magnification : 1.7
                                fillColor: root.accent
                                fg: root.ink
                                dark: root.dark
                                fontFamily: root.fontName
                                onMoved: v => root.setLook("magnification", v)
                            }
                            GlassSlider {
                                width: parent.width
                                from: 0
                                to: 20
                                stepSize: 1
                                decimals: 0
                                leftLabel: "Espacio entre iconos"
                                rightLabel: "6"
                                value: root.dock ? root.dock.spacing : 6
                                fillColor: root.accent
                                fg: root.ink
                                dark: root.dark
                                fontFamily: root.fontName
                                onMoved: v => root.setLook("spacing", Math.round(v))
                            }
                            Text {
                                text: "Ocultar dock"
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            GlassSegmented {
                                model: ["Inteligente", "Siempre", "Nunca"]
                                current: root.dock && root.dock.hideMode === "always" ? 1 : (root.dock && root.dock.hideMode === "never" ? 2 : 0)
                                dark: root.dark
                                fontFamily: root.fontName
                                onPicked: i => root.setLook("hideMode", i === 0 ? "smart" : (i === 1 ? "always" : "never"))
                            }
                            Row {
                                width: parent.width
                                spacing: 10
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Etiquetas"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.dock ? root.dock.showLabels : true; accentColor: root.accent; dark: root.dark; onToggled: v => root.setLook("showLabels", v) }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "Indicadores"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                                GlassSwitch { checked: root.dock ? root.dock.showIndicators : true; accentColor: root.accent; dark: root.dark; onToggled: v => root.setLook("showIndicators", v) }
                            }
                        }
                    }

                    // Paso 4 — sonido (sólo sonidos de interfaz; EQ se muestra, no se toca)
                    Item {
                        width: contentCol.width
                        height: visible ? soundBody.implicitHeight : 0
                        visible: root.step === 4
                        Column {
                            id: soundBody
                            width: parent.width
                            spacing: 12
                            Text {
                                width: parent.width
                                text: "Salida: " + (root.bar && root.bar.sink ? (root.bar.sink.description || root.bar.sink.name || "activa") : "sin salida activa")
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                width: parent.width
                                text: "Ecualizador: Dynamic. Tu EQ de seis biquads y el sink shell27_eq quedan como están."
                                color: root.subInk
                                font.family: root.fontName
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                            Row {
                                width: parent.width
                                spacing: 10
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Sonidos de interfaz"
                                    color: root.ink
                                    font.family: root.fontName
                                    font.pixelSize: 12
                                }
                                GlassSwitch {
                                    checked: root.bar ? root.bar.uiSounds : true
                                    accentColor: root.accent
                                    dark: root.dark
                                    onToggled: v => root.setBar("uiSounds", v)
                                }
                            }
                        }
                    }

                    // Paso 5 — atajos y Siri (sólo lectura + Type-to-Siri)
                    Item {
                        width: contentCol.width
                        height: visible ? keysBody.implicitHeight : 0
                        visible: root.step === 5
                        Column {
                            id: keysBody
                            width: parent.width
                            spacing: 12
                            Text {
                                width: parent.width
                                text: "Super+E  Archivos\nSuper+Mayús+E  Eco\nSuper+G  Modo juego\nSuper+B  Helium\nSuper+Alt+B  Barra\nSuper+Alt+G  Goldberg\nSuper+F5  Escribir a Siri"
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 12
                                lineHeight: 1.5
                            }
                            Rectangle {
                                width: 170
                                height: 34
                                radius: 10
                                color: root.accent
                                Text {
                                    anchors.centerIn: parent
                                    text: "Escribir a Siri"
                                    color: "white"
                                    font.family: root.fontName
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: Quickshell.execDetached(["qs", "-c", "MacInPro27", "ipc", "call", "siri", "open_type"])
                                }
                            }
                            Text {
                                width: parent.width
                                text: "Sin palabra de activación ni micrófono continuo. La voz no se usa."
                                color: root.subInk
                                font.family: root.fontName
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    // Paso 6 — resumen
                    Item {
                        width: contentCol.width
                        height: visible ? summaryBody.implicitHeight : 0
                        visible: root.step === 6
                        Column {
                            id: summaryBody
                            width: parent.width
                            spacing: 12
                            Text {
                                width: parent.width
                                text: root.changed.length
                                      ? "Cambios elegidos (" + root.changed.length + "): " + root.changed.join(", ")
                                      : "No cambiaste nada: dejamos los valores que ya tenías."
                                color: root.ink
                                font.family: root.fontName
                                font.pixelSize: 13
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                width: parent.width
                                text: "Se guardan en ~/.config/macinpro27/macbar/settings.json y macdock/settings.json. Tu fondo, los originales 6K, hyprland.lua, el blur del compositor y el EQ del sistema no se tocan."
                                color: root.subInk
                                font.family: root.fontName
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                            Rectangle {
                                width: 150
                                height: 34
                                radius: 10
                                color: root.card
                                border.width: 1
                                border.color: root.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.16)
                                Text {
                                    anchors.centerIn: parent
                                    text: "Restablecer cambios"
                                    color: root.ink
                                    font.family: root.fontName
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.restoreInitial()
                                }
                            }
                        }
                    }
                }
            }

            Item {
                id: footer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 70
                z: 2
                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    Rectangle {
                        visible: root.step > 0
                        width: 100
                        height: 36
                        radius: 10
                        color: root.card
                        border.width: 1
                        border.color: root.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.16)
                        Text { anchors.centerIn: parent; text: "Atrás"; color: root.ink; font.family: root.fontName; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: root.step = Math.max(0, root.step - 1) }
                    }
                    Rectangle {
                        width: 110
                        height: 36
                        radius: 10
                        color: root.accent
                        Text {
                            anchors.centerIn: parent
                            text: root.step < root.steps.length - 1 ? "Siguiente" : "Listo"
                            color: "white"
                            font.family: root.fontName
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (root.step < root.steps.length - 1) { root.step++; flick.contentY = 0; }
                                else { root.finish(); if (root.hub && root.hub.openSettings) root.hub.openSettings("general"); }
                            }
                        }
                    }
                }
            }

            // Primer arranque: pantalla estilo Setup Assistant con paleta Golden Gate.
            Rectangle {
                id: helloScreen
                anchors.fill: parent
                radius: 16
                z: 10
                visible: root.step === 0 && !root.welcomeUpdate
                color: "#FFFBF4"
                gradient: Gradient {
                    GradientStop { position: 0; color: "#FFFBF3" }
                    GradientStop { position: 0.5; color: "#F6E7D0" }
                    GradientStop { position: 1; color: "#C9D2DA" }
                }
                clip: true

                Image {
                    anchors.fill: parent
                    source: Qt.resolvedUrl("../assets/welcome-glass.svg")
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: 0.08
                }

                // Resplandor dorado detrás de los saludos.
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 120
                    width: 420
                    height: 320
                    radius: 160
                    opacity: 0.34
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#FFD9A0" }
                        GradientStop { position: 1; color: "#FFD9A000" }
                    }
                }

                function replay() {
                    heroIntro.stop();
                    helloA.opacity = 0; helloA.y = 212;
                    helloB.opacity = 0; helloB.y = 292;
                    helloC.opacity = 0; helloC.y = 348;
                    heroNote.opacity = 0; heroNote.y = 422;
                    beginBtn.opacity = 0; beginBtn.y = 532;
                    heroIntro.start();
                }
                Component.onCompleted: replay()
                onVisibleChanged: if (visible) replay()

                SequentialAnimation {
                    id: heroIntro
                    ParallelAnimation {
                        NumberAnimation { target: helloA; property: "opacity"; from: 0; to: 1; duration: 760; easing.type: Easing.OutCubic }
                        NumberAnimation { target: helloA; property: "y"; from: 212; to: 190; duration: 760; easing.type: Easing.OutCubic }
                    }
                    PauseAnimation { duration: 120 }
                    ParallelAnimation {
                        NumberAnimation { target: helloB; property: "opacity"; from: 0; to: 1; duration: 720; easing.type: Easing.OutCubic }
                        NumberAnimation { target: helloB; property: "y"; from: 292; to: 270; duration: 720; easing.type: Easing.OutCubic }
                    }
                    PauseAnimation { duration: 120 }
                    ParallelAnimation {
                        NumberAnimation { target: helloC; property: "opacity"; from: 0; to: 1; duration: 720; easing.type: Easing.OutCubic }
                        NumberAnimation { target: helloC; property: "y"; from: 348; to: 326; duration: 720; easing.type: Easing.OutCubic }
                    }
                    PauseAnimation { duration: 160 }
                    ParallelAnimation {
                        NumberAnimation { target: heroNote; property: "opacity"; from: 0; to: 1; duration: 620; easing.type: Easing.OutCubic }
                        NumberAnimation { target: heroNote; property: "y"; from: 422; to: 406; duration: 620; easing.type: Easing.OutCubic }
                        NumberAnimation { target: beginBtn; property: "opacity"; from: 0; to: 1; duration: 620; easing.type: Easing.OutCubic }
                        NumberAnimation { target: beginBtn; property: "y"; from: 532; to: 516; duration: 620; easing.type: Easing.OutCubic }
                    }
                }

                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 72
                    width: 42
                    height: 52
                    source: Qt.resolvedUrl("../assets/apple-logo-black.svg")
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                }

                Text {
                    id: helloA
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 190
                    text: "Hello"
                    color: "#2C2A28"
                    font.family: "Nunito"
                    font.pixelSize: 68
                    font.italic: true
                    font.weight: Font.Light
                    opacity: 0
                }
                Text {
                    id: helloB
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 270
                    text: "hola"
                    color: "#A9702E"
                    font.family: "Nunito"
                    font.pixelSize: 42
                    font.italic: true
                    font.weight: Font.Light
                    opacity: 0
                }
                Text {
                    id: helloC
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 326
                    text: "bonjour"
                    color: "#5C7180"
                    font.family: "Liberation Serif"
                    font.pixelSize: 36
                    font.italic: true
                    opacity: 0
                }

                Column {
                    id: heroNote
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 406
                    spacing: 6
                    opacity: 0
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Bienvenido a tu MacInPro27"
                        color: "#1D1D1F"
                        font.family: root.fontName
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Hecho en Mexicali · sin instalaciones ni permisos"
                        color: "#6E6E73"
                        font.family: root.fontName
                        font.pixelSize: 11
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 470
                    spacing: 7
                    Repeater {
                        model: root.steps
                        delegate: Rectangle {
                            required property int index
                            width: index === 0 ? 18 : 6
                            height: 6
                            radius: 3
                            color: index === 0 ? root.accent : Qt.rgba(0, 0, 0, 0.16)
                        }
                    }
                }

                Rectangle {
                    id: beginBtn
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 516
                    width: 168
                    height: 42
                    radius: 12
                    color: root.accent
                    opacity: 0
                    Text {
                        anchors.centerIn: parent
                        text: "Empezar"
                        color: "white"
                        font.family: root.fontName
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { root.step = 1; flick.contentY = 0; }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 584
                    text: "Omitir configuración"
                    color: "#6E6E73"
                    font.family: root.fontName
                    font.pixelSize: 11
                    MouseArea { anchors.fill: parent; onClicked: root.finish() }
                }
            }
        }
    }
}
