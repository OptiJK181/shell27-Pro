#!/usr/bin/env bash
# FUENTE ÚNICA DE VERDAD: todo ajuste nuevo se añade aquí (o en patch-qml.py /
# patch-macshell.py / patch-airdrop.py) y se verifica en shell27-install --doctor.
# Nada se quede suelto.
# Restaura TODAS las personalizaciones después de instalar/actualizar shell27.
# Se ejecuta solo desde el envoltorio ~/.local/bin/shell27-install, o a mano:
#   ~/.local/share/shell27-custom/restore.sh
set -euo pipefail

CUSTOM="$HOME/.local/share/shell27-custom"
HYPR="$HOME/.config/hypr"
CONFIG="$HOME/.config"
BIN="$HOME/.local/bin"
LOG="$CUSTOM/last-restore.log"
RESTART_SHELL=0

if [ -f "$LOG" ] && [ "$(wc -c < "$LOG" | tr -d ' ')" -gt 1048576 ]; then mv -f "$LOG" "$LOG.old"; fi
mkdir -p "$CUSTOM"
exec > >(tee -a "$LOG") 2>&1
echo "──────────────────────────────────────────────"
echo "$(date '+%F %T') Restaurando personalizaciones shell27..."

# 1) Módulo de Hyprland: archivo propio que el updater nunca escribe.
install -m 644 "$CUSTOM/shell27-custom.lua" "$HYPR/shell27-custom.lua"
echo "  ✓ módulo -> $HYPR/shell27-custom.lua"
install -m 755 "$CUSTOM/shell27-eco.sh" "$HOME/.config/hypr-shell27/scripts/shell27-eco.sh" 2>/dev/null || true
echo "  ✓ helper eco (Super+Shift+E) instalado; Super+E sigue abriendo Thunar"
install -m 755 "$CUSTOM/shell27-gamemode" "$BIN/shell27-gamemode"
install -m 755 "$CUSTOM/shell27-gaming.sh" "$HOME/.config/hypr-shell27/scripts/shell27-gaming.sh"
install -m 755 "$CUSTOM/macshell-gaming.sh" "$HOME/.config/hypr-macshell/scripts/macshell-gaming.sh" 2>/dev/null || true
echo "  ✓ Game Mode (Super+G) integrado en shell27 y en el MacShell de respaldo"

# 2) Reparar hyprland.lua sin borrar nada del usuario.
python3 - "$HYPR/hyprland.lua" <<'PY'
import re, sys
from pathlib import Path

p = Path(sys.argv[1])
s = p.read_text()

# Un único require, apuntando siempre a nuestro módulo.
s, n = re.subn(r'require\("(?:macshell|shell27|shell27-custom)"\)', 'require("shell27-custom")', s)
if n == 0:
    s = s.rstrip() + '\n\n-- >>> shell27 personalizado >>>\nrequire("shell27-custom")\n-- <<< shell27 personalizado <<<\n'

# Ningún atajo debe seguir llamando al MacShell de respaldo.
s = s.replace('qs -c MacShell ipc call gaming toggle', 'qs -c shell27 ipc call gaming toggle')
s = s.replace('-- <<< MacShell <<<', '-- <<< shell27 <<<')

# La barra se ve nítida: Hyprland NO debe aplicar blur extra sobre macbarbg.
lines = [ln for ln in s.splitlines() if not ('macbarbg' in ln and 'layer_rule' in ln)]
s = "\n".join(lines).rstrip() + "\n"

needed = [
    '-- shell27-start se lanza desde require("shell27-custom") más abajo',
    "sh -c 'sleep 6; pgrep -x vesktop >/dev/null || exec /opt/vesktop/vesktop'",
    "no_auto_hdr  = true,",
    'hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("gtk-launch helium"))',
    'hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("/home/drew/.local/bin/rice-shot region --edit"))',
    'hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("/home/drew/.local/bin/rice-shot active"))',
    'hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("/home/drew/.local/bin/rice-record toggle"))',
    'hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("env RICE_SHOWCASE=1 kitty --hold /home/drew/.local/bin/rice-term"))',
    'hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("/home/drew/.local/bin/rice-theme"))',
    'hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("/home/drew/.local/bin/rice-wall"))',
]
missing = [x for x in needed if x not in s]
if missing:
    s += "\n-- >>> personalizaciones restauradas >>>\n" + "\n".join(missing) + "\n-- <<< personalizaciones restauradas <<<\n"
p.write_text(s)
print("  ✓ hyprland.lua: require, Vesktop, no_auto_hdr, rice showcase y barra nítida")
PY

# 3) Lock screen de shell27 en el hook de suspensión.
python3 - "$HYPR/hypridle.conf" <<'PY'
import re, sys
from pathlib import Path
p = Path(sys.argv[1])
s = p.read_text()
lock = "sh /home/drew/.config/quickshell/shell27-lock/lock-via-ipc.sh"
s, n = re.subn(r'^\s*before_sleep_cmd\s*=.*$', '    before_sleep_cmd = ' + lock, s, flags=re.M)
if n == 0:
    s = s.rstrip() + '\n\ngeneral {\n    before_sleep_cmd = ' + lock + '\n}\n'
p.write_text(s.rstrip() + "\n")
print("  ✓ hypridle.conf: lock de shell27")
PY

# 4) Ajustes del usuario: NUNCA se sobrescriben. La copia maestra sólo se usa
#    si el archivo no existe (por ejemplo, tras reinstalar desde cero).
python3 - "$CUSTOM/settings" "$CONFIG" <<'PY'
import shutil, sys
from pathlib import Path
src, cfg = Path(sys.argv[1]), Path(sys.argv[2])
mapping = {
    "macbar.json": cfg / "macbar/settings.json",
    "macdock.json": cfg / "macdock/settings.json",
    "pinned.json": cfg / "macdock/pinned.json",
    "macwidgets.json": cfg / "macwidgets/settings.json",
}
for name, dst in mapping.items():
    if not dst.exists():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src / name, dst)
        print("  ✓ ajustes creados por primera vez:", dst)
print("  ✓ ajustes del usuario conservados (magnificación, glass, etc.)")
PY

# 4b) Silenciar el WARN de screencopy de Quickshell (eliminado el ruido sin cambiar el glass).
ENVF="$CONFIG/shell27/env"
mkdir -p "$(dirname "$ENVF")"
[ -f "$ENVF" ] || cp -a "$CUSTOM/env" "$ENVF"
ENV_BEFORE=$(sha256sum "$ENVF" | cut -d' ' -f1)
RULES='export QT_LOGGING_RULES="*.debug=false;quickshell.wayland.screencopy.hyprland.warning=false;qt.qpa.services.warning=false"'
if grep -q '^export QT_LOGGING_RULES=' "$ENVF"; then
    sed -i "s|^export QT_LOGGING_RULES=.*|$RULES|" "$ENVF"
else
    echo "$RULES" >> "$ENVF"
fi
echo "  ✓ QT_LOGGING_RULES aplicado (debug off, sin cambios visuales)"

# 4b-2) Menos fragmentación de memoria: mismo render, proceso más estable al correr todo el día.
ARENAS='export MALLOC_ARENA_MAX="${MALLOC_ARENA_MAX:-2}"'
if grep -q '^export MALLOC_ARENA_MAX=' "$ENVF"; then
    sed -i "s|^export MALLOC_ARENA_MAX=.*|$ARENAS|" "$ENVF"
else
    echo "$ARENAS" >> "$ENVF"
fi
echo "  ✓ MALLOC_ARENA_MAX=2 aplicado"

# 4b-3) Esta máquina tiene iGPU Intel: forzar el backend VDPAU va_gl evita el
#       WARN "Failed to open VDPAU backend libvdpau_nvidia.so" al cargar Qt multimedia.
#       Se aplica al shell activo y al MacShell de respaldo.
VDPAU='export VDPAU_DRIVER=va_gl'
for f in "$ENVF" "$CONFIG/macshell/env" "$CUSTOM/env"; do
    mkdir -p "$(dirname "$f")"
    [ -f "$f" ] || : > "$f"
    if grep -q '^export VDPAU_DRIVER=' "$f"; then
        sed -i "s|^export VDPAU_DRIVER=.*|$VDPAU|" "$f"
    else
        echo "$VDPAU" >> "$f"
    fi
done
echo "  ✓ VDPAU_DRIVER=va_gl aplicado (shell27, MacShell y maestro)"

# 4b-4) VA-API de Intel forzado para apps Qt: vídeo por iHD, no por CPU.
#       No toca tema, fuentes, iconos ni animaciones.
LIBVA='export LIBVA_DRIVER_NAME=iHD'
for f in "$ENVF" "$CONFIG/macshell/env" "$CUSTOM/env"; do
    mkdir -p "$(dirname "$f")"
    [ -f "$f" ] || : > "$f"
    if grep -q '^export LIBVA_DRIVER_NAME=' "$f"; then
        sed -i "s|^export LIBVA_DRIVER_NAME=.*|$LIBVA|" "$f"
    else
        echo "$LIBVA" >> "$f"
    fi
done
echo "  ✓ LIBVA_DRIVER_NAME=iHD aplicado (shell27, MacShell y maestro)"

# 4b-3) Fondos Tahoe optimizados para el día a día: 6016² -> 3008² (4x menos píxeles).
#       Los originales 6K se conservan; sólo se regenera la copia si falta.
WALL="$HOME/Pictures/Wallpapers/Apple/macOS 10 Cheetah to 26 Tahoe"
D4="$WALL/26-Tahoe-Dark-4K.png"
L4="$WALL/26-Tahoe-Light-4K.png"
for pair in "$WALL/26-Tahoe-Dark-6K.png:$D4" "$WALL/26-Tahoe-Light-6K.png:$L4"; do
    src=${pair%%:*}
    dst=${pair#*:}
    [ -s "$dst" ] && continue
    [ -f "$src" ] || continue
    if command -v magick >/dev/null 2>&1; then
        magick "$src" -filter Lanczos -resize 3008x3008 -strip -define png:compression-level=9 "$dst"
        echo "  ✓ fondo optimizado regenerado: $(basename "$dst")"
    else
        echo "  ! falta $(basename "$dst") y magick no está disponible" >&2
    fi
done
echo "  ✓ fondos Tahoe optimizados (los 6K originales intactos)"

# 4c) Extras MacTahoe: iconos oscuros fijos y tema GTK según el modo del shell.
SYNC="$CUSTOM/shell27-gtk-sync.sh"
[ -f "$SYNC" ] && install -m 755 "$SYNC" "$BIN/shell27-gtk-sync.sh"
MODE=$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("dark" if d.get("darkMode", True) is True else "light")' "$CONFIG/macbar/settings.json" 2>/dev/null || echo dark)
if [ -x "$BIN/shell27-gtk-sync.sh" ]; then
    "$BIN/shell27-gtk-sync.sh" "$MODE" >/dev/null 2>&1 || "$SYNC" "$MODE" >/dev/null 2>&1 || true
fi
# Los iconos NO cambian con el modo: MacOS-Like-Dark es parte del perfil protegido.
for ini in "$CONFIG/gtk-3.0/settings.ini" "$CONFIG/gtk-4.0/settings.ini"; do
    [ -f "$ini" ] || continue
    sed -i 's/^gtk-icon-theme-name *=.*/gtk-icon-theme-name=MacOS-Like-Dark/' "$ini"
done
grep -q '^export QS_ICON_THEME=' "$ENVF" || echo 'export QS_ICON_THEME=MacOS-Like-Dark' >> "$ENVF"
sed -i 's/^export QS_ICON_THEME=.*/export QS_ICON_THEME=MacOS-Like-Dark/' "$ENVF"
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface icon-theme 'MacOS-Like-Dark' 2>/dev/null || true
fi
if [ "$(sha256sum "$ENVF" | cut -d' ' -f1)" != "$ENV_BEFORE" ]; then RESTART_SHELL=1; fi
echo "  ✓ MacOS-Like-Dark fijo; GTK en modo $MODE (MacTahoe-${MODE^}) aplicado"

# 5) Fuentes que shell27 busca en ~/.local/share/fonts (evita WARN de FontLoader).
NUN=$(fc-match -f '%{file}\n' Nunito 2>/dev/null | head -n1 || true)
SER=$(fc-match -f '%{file}\n' 'Noto Serif Display' 2>/dev/null | head -n1 || true)
[ -n "$NUN" ] && mkdir -p ~/.local/share/fonts/Nunito && ln -sfn "$NUN" ~/.local/share/fonts/Nunito/Nunito.ttf
[ -n "$SER" ] && mkdir -p ~/.local/share/fonts/NotoSerifDisplay && ln -sfn "$SER" ~/.local/share/fonts/NotoSerifDisplay/NotoSerifDisplay.ttf
RUNDE_DIR="$HOME/.local/share/fonts/OpenRunde"
mkdir -p "$RUNDE_DIR"
for f in "$HOME/.config/quickshell/shell27/assets/fonts/OpenRunde-"*.otf; do
    [ -f "$f" ] && ln -sfn "$f" "$RUNDE_DIR/$(basename "$f")"
done
fc-cache -f "$RUNDE_DIR" >/dev/null 2>&1 || true
echo "  ✓ fuentes Nunito / Noto Serif Display / OpenRunde enlazadas"

# 5b) Logo del About: Mac mini (Icons8). about-info.sh prefiere .svg sobre .png,
#     así que quitamos cualquier SVG viejo; no hace falta tocar QML.
ABOUT_ASSETS="$CONFIG/quickshell/shell27/assets"
mkdir -p "$ABOUT_ASSETS"
rm -f "$ABOUT_ASSETS/linux-logo.svg"
if ! cmp -s "$CUSTOM/assets/linux-logo.png" "$ABOUT_ASSETS/linux-logo.png"; then
    install -m 644 "$CUSTOM/assets/linux-logo.png" "$ABOUT_ASSETS/linux-logo.png"
    RESTART_SHELL=1
    echo "  ✓ logo Mac mini del About instalado (se refresca el shell)"
else
    echo "  ✓ logo Mac mini del About ya instalado"
fi

# 5c) Buscar actualizaciones: maestro unificado (GitHub + doctor + quickshell
#     retenido + shim de pacman + Bluetooth + EQ + gaming). Sólo lectura.
if ! cmp -s "$CUSTOM/check-update.sh" "$ABOUT_ASSETS/check-update.sh"; then
    install -m 755 "$CUSTOM/check-update.sh" "$ABOUT_ASSETS/check-update.sh"
    echo "  ✓ check-update.sh unificado instalado (perfil shell27 en Buscar actualizaciones)"
else
    echo "  ✓ check-update.sh unificado ya instalado"
fi

# 6) Warnings QML de upstream (FinderApp, WindowBar, Installer, MacBar).
PATCH_OUT=$(python3 "$CUSTOM/patch-qml.py")
printf '%s\n' "$PATCH_OUT"
if printf '%s\n' "$PATCH_OUT" | grep -q 'parcheado'; then RESTART_SHELL=1; fi

# MacShell de respaldo: misma detección de juegos y toggle manual que shell27.
MACSHELL_PATCH_OUT=$(python3 "$CUSTOM/patch-macshell.py" 2>&1)
printf '%s\n' "$MACSHELL_PATCH_OUT"

# AirDrop debe hablar HTTPS, igual que LocalSend 1.17+ (certificado propio).
AIRDROP_OUT=$(python3 "$CUSTOM/patch-airdrop.py" 2>&1)
printf '%s\n' "$AIRDROP_OUT"
if printf '%s\n' "$AIRDROP_OUT" | grep -q 'AirDrop HTTPS ('; then RESTART_SHELL=1; fi

# 7) Reinstalar los envoltorios (el updater vuelve a poner sus symlinks).
rm -f "$BIN/shell27-install" "$BIN/shell27-update"
install -m 755 "$CUSTOM/shell27-install.guard" "$BIN/shell27-install"
printf '%s\n' '#!/usr/bin/env bash' 'exec "$HOME/.local/bin/shell27-install" --update --yes "$@"' > "$BIN/shell27-update"
chmod 755 "$BIN/shell27-update"
ln -sfn "$CUSTOM/restore.sh" "$BIN/shell27-restore"
chmod 755 "$CUSTOM/rebuild-quickshell.sh" 2>/dev/null || true
ln -sfn "$CUSTOM/rebuild-quickshell.sh" "$BIN/shell27-rebuild-quickshell"
chmod 755 "$CUSTOM/shell27-reset.sh" 2>/dev/null || true
ln -sfn "$CUSTOM/shell27-reset.sh" "$BIN/shell27-reset"
echo "  ✓ envoltorios shell27-install / shell27-update / shell27-restore / shell27-rebuild-quickshell / shell27-reset"

# 7b) Plymouth: activo el original de CachyOS; el tema Apple queda como respaldo.
#     Cambiarlo exige sudo (initramfs + hash de Limine), así que no se hace aquí.
install -m 755 "$CUSTOM/shell27-plymouth-apply" "$BIN/shell27-plymouth-apply"
case "$(grep '^Theme=' /etc/plymouth/plymouthd.conf 2>/dev/null)" in
    *cachyos-bootanimation*) echo "  ✓ Plymouth original de CachyOS activo" ;;
    *shell27-apple*)         echo "  ✓ Plymouth Apple activo (respaldo)" ;;
    *)                       echo "  ! Plymouth sin tema reconocido; revisa plymouthd.conf" ;;
esac

install -m 755 "$CUSTOM/shell27-check" "$BIN/shell27-check"
install -m 755 "$CUSTOM/shell27-health-check" "$BIN/shell27-health-check"
install -m 755 "$CUSTOM/shell27-estado" "$BIN/shell27-estado"
install -m 755 "$CUSTOM/shell27-perf" "$BIN/shell27-perf"
install -m 755 "$CUSTOM/shell27-hoy" "$BIN/shell27-hoy"
install -m 755 "$CUSTOM/shell27-audio" "$BIN/shell27-audio"
install -m 755 "$CUSTOM/shell27-recover" "$BIN/shell27-recover"
echo "  ✓ shell27-check / health-check / estado / perf / hoy / audio / recover instalados"

# 7b) Apps: GPU sin cambiar apariencia (Helium, Spotify, Vesktop).
install -m 644 "$CUSTOM/helium-browser-flags.conf" "$HOME/.config/helium-browser-flags.conf"
install -m 644 "$CUSTOM/spotify-launcher.conf" "$HOME/.config/spotify-launcher.conf"
install -m 644 "$CUSTOM/vesktop-flags.conf" "$HOME/.config/vesktop-flags.conf"
# Vesktop no lee un flags.conf: wrapper + override del .desktop (Wayland nativo).
install -m 755 "$CUSTOM/vesktop-gpu" "$BIN/vesktop"
mkdir -p "$HOME/.local/share/applications"
install -m 644 "$CUSTOM/applications/vesktop.desktop" "$HOME/.local/share/applications/vesktop.desktop"
command -v update-desktop-database >/dev/null 2>&1 \
    && update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
echo "  ✓ Helium / Spotify / Vesktop con GPU; Vesktop en Wayland, sin tocar la interfaz"

# 7b-1) Hyprland no usa el autostart de Plasma: esconder lo que no corre.
#       Vesktop y CachyOS Hello se quedan; tampoco se toca Limine.
mkdir -p "$HOME/.config/autostart"
python3 - <<'PY'
from pathlib import Path
autostart = Path.home() / ".config/autostart"
hide = [
    "baloo_file", "gmenudbusmenuproxy", "kaccess",
    "org.kde.plasma-fallback-session-restore", "org.kde.plasmashell",
    "polkit-kde-authentication-agent-1", "powerdevil", "xembedsniproxy",
]
for name in hide:
    p = autostart / f"{name}.desktop"
    txt = ("[Desktop Entry]\nType=Application\n"
           f"Name={name}\nHidden=true\nNoDisplay=true\n")
    if not p.exists() or p.read_text(encoding="utf-8") != txt:
        p.write_text(txt, encoding="utf-8")
PY
echo "  ✓ autostart de Plasma/KDE escondido (Vesktop y CachyOS intactos)"

# 7a) Greeter: greetd -> MacGreeter. shell27-start ya no invoca al sync de MacShell,
#     así que lo reinstalamos como unidad de usuario y lo disparamos al cambiar ajustes.
install -m 755 "$CUSTOM/shell27-greeter-sync.sh" "$BIN/shell27-greeter-sync"
mkdir -p "$HOME/.config/systemd/user"
install -m 644 "$CUSTOM/systemd/user/shell27-greeter-sync.service" "$HOME/.config/systemd/user/shell27-greeter-sync.service"
install -m 644 "$CUSTOM/systemd/user/shell27-greeter-sync.path" "$HOME/.config/systemd/user/shell27-greeter-sync.path"
systemctl --user daemon-reload >/dev/null 2>&1 || true
systemctl --user enable --now shell27-greeter-sync.path >/dev/null 2>&1 || true
"$BIN/shell27-greeter-sync" >/dev/null 2>&1 || true
echo "  ✓ greeter MacGreeter sincronizado con shell27 (se actualiza solo al cambiar ajustes)"

# 7a-2) Salud periódica: doctor diario que avisa sólo si hay fallos.
UNITDIR="$HOME/.config/systemd/user"
install -m 644 "$CUSTOM/systemd/user/shell27-health-check.service" "$UNITDIR/shell27-health-check.service"
install -m 644 "$CUSTOM/systemd/user/shell27-health-check.timer" "$UNITDIR/shell27-health-check.timer"
systemctl --user daemon-reload >/dev/null 2>&1 || true
systemctl --user enable --now shell27-health-check.timer >/dev/null 2>&1 || true
echo "  ✓ timer de salud diario activado (sólo avisa si falla)"

# 7c) Game Mode (Super+G): configuración de usuario y shim contra los avisos de
#     ioprio de gamemoded 1.8.2. Esta parte no toca /etc, grupos ni el arranque;
#     la regla polkit puntual del gobernador se instaló una sola vez aparte.
install -m 644 "$CUSTOM/gamemode.ini" "$HOME/.config/gamemode.ini"
mkdir -p "$CUSTOM/empty-dir" "$CUSTOM/lib" "$HOME/.config/systemd/user/gamemoded.service.d"
if command -v cc >/dev/null 2>&1; then
    cc -O2 -fPIC -shared -o "$CUSTOM/lib/gamemode-shell27.so" \
        "$CUSTOM/gamemode-shell27.c" -ldl >/dev/null 2>&1 || true
fi
if [ -f "$CUSTOM/lib/gamemode-shell27.so" ]; then
    DROPIN="$HOME/.config/systemd/user/gamemoded.service.d/10-shell27-no-pkexec.conf"
    SHIM_HASH=$(sha256sum "$CUSTOM/lib/gamemode-shell27.so" | cut -d' ' -f1)
    HASHFILE="$CUSTOM/lib/gamemode-shim.sha256"
    need_gamemode_restart=0
    if [ ! -f "$DROPIN" ] || ! grep -qF "LD_PRELOAD=$CUSTOM/lib/gamemode-shell27.so" "$DROPIN"; then
        cat > "$DROPIN" <<EOF
[Service]
Environment=LD_PRELOAD=$CUSTOM/lib/gamemode-shell27.so
EOF
        need_gamemode_restart=1
    fi
    if [ ! -f "$HASHFILE" ] || [ "$(cat "$HASHFILE")" != "$SHIM_HASH" ]; then
        printf '%s\n' "$SHIM_HASH" > "$HASHFILE"
        need_gamemode_restart=1
    fi
    # Sólo reiniciar gamemoded cuando el drop-in o el shim cambiaron de verdad;
    # así el doctor (que corre restore) no genera reinicios innecesarios.
    if [ "$need_gamemode_restart" = 1 ] || ! systemctl --user is-active gamemoded >/dev/null 2>&1; then
        systemctl --user daemon-reload >/dev/null 2>&1 || true
        if "$BIN/shell27-gamemode" status 2>/dev/null | grep -q '^on$'; then
            "$BIN/shell27-gamemode" off >/dev/null 2>&1 || true
            RESTART_SHELL=1
        fi
        systemctl --user try-restart gamemoded >/dev/null 2>&1 || true
    fi
    echo "  ✓ Game Mode sin errores de ioprio (config de usuario + shim)"
else
    echo "  ! shim de Game Mode no compilado; se mantiene la config de usuario"
fi
# Regla polkit puntual del gobernador y salida del EQ: se reaplican si faltan.
# La contraseña NUNCA se guarda: sudo -n sólo funciona si hay permiso/cache.
# Primero comprobar la autorización real: evita decenas de intentos sudo -n
# fallidos en el journal cuando la regla ya está activa (rules.d es 750).
if command -v pkcheck >/dev/null 2>&1 \
    && pkcheck --action-id com.feralinteractive.GameMode.governor-helper --process $$ >/dev/null 2>&1; then
    echo "  ✓ regla polkit de GameMode ya activa"
elif [ -f "$CUSTOM/polkit/50-shell27-gamemode.rules" ]; then
    sudo -n install -m 644 "$CUSTOM/polkit/50-shell27-gamemode.rules" \
        /etc/polkit-1/rules.d/50-shell27-gamemode.rules >/dev/null 2>&1 \
        && echo "  ✓ regla polkit de GameMode aplicada" \
        || echo "  ! falta la regla polkit de GameMode (instalar con sudo cuando haya contraseña)"
else
    echo "  ! falta la copia maestra de la regla polkit en $CUSTOM/polkit"
fi
# intel_pstate/HWP equilibrado hacia rendimiento: governor powersave del
# driver P-state (no es modo lento), turbo y techo 4.8 GHz intactos.
if [ -f "$CUSTOM/tlp-shell27.conf" ]; then
    if [ -f /etc/tlp.d/99-shell27-perf.conf ] \
        && cmp -s "$CUSTOM/tlp-shell27.conf" /etc/tlp.d/99-shell27-perf.conf; then
        echo "  ✓ drop-in de TLP ya instalado (EPP balance_performance)"
    elif sudo -n install -m 644 "$CUSTOM/tlp-shell27.conf" \
        /etc/tlp.d/99-shell27-perf.conf >/dev/null 2>&1; then
        sudo -n systemctl restart tlp >/dev/null 2>&1 || true
        echo "  ✓ drop-in de TLP instalado (turbo y 4.8 GHz intactos)"
    else
        echo "  ! drop-in de TLP pendiente: ejecuta shell27-install con contraseña"
    fi
else
    echo "  ! falta la copia maestra del drop-in de TLP"
fi
if pactl list short sinks 2>/dev/null | grep -q 'shell27_eq'; then
    pactl set-default-sink shell27_eq >/dev/null 2>&1 || true
    echo "  ✓ salida por defecto = shell27_eq"
fi

# 7b) Finder de shell27 como aplicación lanzable y fijada en el dock.
#     Super+E sigue abriendo Thunar; esto sólo añade el clon de Finder ya incluido.
mkdir -p "$HOME/.local/share/applications"
for desktop in "$CUSTOM"/applications/*.desktop; do
    [ -f "$desktop" ] && install -m 644 "$desktop" "$HOME/.local/share/applications/$(basename "$desktop")"
done
python3 - "$CONFIG/macdock/pinned.json" <<'PY'
import json, sys
p = sys.argv[1]
try:
    pins = json.load(open(p))
    if not isinstance(pins, list):
        pins = []
except Exception:
    pins = []
anchor = pins.index("thunar") + 1 if "thunar" in pins else 0
changed = False
for app in ("shell27-finder",):
    if app not in pins:
        pins.insert(anchor, app)
        anchor += 1
        changed = True
if changed:
    with open(p, "w") as f:
        json.dump(pins, f, indent=2)
        f.write("\n")
PY
echo "  ✓ Finder de shell27 en el dock; Thunar sigue siendo el gestor de Super+E"

# 7e) Modo Goldberg: showcase privado y reversible (comando Goldberg / Super+Alt+G).
install -m 755 "$CUSTOM/goldberg/goldberg.sh" "$BIN/goldberg"
for alias in Goldberg GOLDBERG; do ln -sfn "$BIN/goldberg" "$BIN/$alias"; done
if command -v magick >/dev/null 2>&1 && [ ! -f "$CUSTOM/goldberg/black.png" ]; then
    magick -size 1920x1080 xc:'#000000' "$CUSTOM/goldberg/black.png"
fi
for desktop in "$CUSTOM"/goldberg/desktop/*.desktop; do
    [ -f "$desktop" ] && install -m 644 "$desktop" "$HOME/.local/share/applications/$(basename "$desktop")"
done
echo "  ✓ modo Goldberg listo (Goldberg / goldberg / GOLDBERG y Super+Alt+G)"

# 7f) Comprobación rápida tras arranque en frío (el asistente nunca ejecuta reboot).
install -m 755 "$CUSTOM/shell27-postboot-check" "$BIN/shell27-postboot-check"
echo "  ✓ shell27-postboot-check instalado"

# 7g) Bluetooth genérico: BlueZ 5.88 no expone AutoConnect, así que reconectamos
#     cualquier dispositivo emparejado y de confianza por servicio de usuario.
install -m 755 "$CUSTOM/shell27-bluetooth-autoconnect" "$BIN/shell27-bluetooth-autoconnect"
install -m 755 "$CUSTOM/shell27-syu" "$BIN/shell27-syu"
BT_UNITS="$HOME/.config/systemd/user"
mkdir -p "$BT_UNITS"
install -m 644 "$CUSTOM/systemd/user/shell27-bluetooth-autoconnect.service" "$BT_UNITS/shell27-bluetooth-autoconnect.service"
install -m 644 "$CUSTOM/systemd/user/shell27-bluetooth-autoconnect.timer" "$BT_UNITS/shell27-bluetooth-autoconnect.timer"
systemctl --user daemon-reload >/dev/null 2>&1 || true
systemctl --user enable --now shell27-bluetooth-autoconnect.timer >/dev/null 2>&1 || true
echo "  ✓ autoconnect Bluetooth genérico instalado (timer cada 5 min; status/skip/off)"

# 7h) Perfil visual heredado de MacShell: con batería desactivaba blur y
#     animaciones. TLP sigue al mando de la CPU; aquí sólo se protege la estética.
systemctl --user disable --now mac-power-profile.timer mac-power-profile.service >/dev/null 2>&1 || true
echo "  ✓ perfil visual de MacShell desactivado (blur/animaciones intactos con batería)"

# 7i) Apple Music quedó descartado: el lock screen no consulta su catálogo en cada
#     cambio de canción. El Process existente cae al fallback de Spotify Canvas.
python3 - <<'PY'
from pathlib import Path
STUB = '''#!/usr/bin/env python3
# shell27: Apple Music desactivado; se usa Spotify Canvas.
# stdout vacío: el lock screen cae al fallback de Spotify Canvas.
import sys
sys.exit(0)
'''
for rel in ("shell27-lock/apple-motion.py", "MacLock/apple-motion.py"):
    path = Path.home() / ".config/quickshell" / rel
    if not path.is_file() or path.read_text() == STUB:
        continue
    path.write_text(STUB)
    print("  ✓ Apple Motion desactivado en " + rel)
PY

# 7c) Presets de audio: ecualizador real de PipeWire para los 6 perfiles del panel.
install -m 755 "$CUSTOM/shell27-eq-ctl" "$BIN/shell27-eq-ctl"
if [ -x "$BIN/shell27-eq-ctl" ]; then
    "$BIN/shell27-eq-ctl" regenerate >/dev/null 2>&1 || true
fi
echo "  ✓ shell27-eq-ctl instalado (EQ real de los presets)"

# 7d) El preset vuelve a aplicarse al iniciar sesión: PipeWire reapunta al sink físico.
UNIT_DIR="$HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"
install -m 644 "$CUSTOM/shell27-eq.service" "$UNIT_DIR/shell27-eq.service"
install -m 755 "$CUSTOM/shell27-eq-check.sh" "$BIN/shell27-eq-check"
install -m 644 "$CUSTOM/shell27-eq-check.service" "$UNIT_DIR/shell27-eq-check.service"
install -m 644 "$CUSTOM/shell27-eq-check.timer" "$UNIT_DIR/shell27-eq-check.timer"
systemctl --user daemon-reload >/dev/null 2>&1 || true
systemctl --user enable shell27-eq.service >/dev/null 2>&1 || true
systemctl --user enable shell27-eq-check.timer >/dev/null 2>&1 || true
systemctl --user start shell27-eq-check.timer >/dev/null 2>&1 || true
echo "  ✓ servicio shell27-eq y verificación post-arranque habilitados"

# 7b) Siri sin control por voz: el wake word queda apagado incluso tras actualizar.
python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.config/quickshell/shell27/siri_settings.json")
try:
    with open(p, encoding="utf-8") as f:
        data = json.load(f)
except FileNotFoundError:
    data = {}
data["wake_word_enabled"] = False
data.setdefault("enabled", True)
with open(p, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
PY
# El --stop-daemon de upstream envía SIGINT y este daemon lo ignora; usar SIGTERM.
python3 - <<'PY'
import glob, os, signal, time
from pathlib import Path

runtime = Path(os.environ.get("XDG_RUNTIME_DIR", "/tmp"))
pidfile = runtime / f"shell27-siri-{os.getuid()}.pid"

def kill(pid, sig):
    try:
        os.kill(pid, sig)
        return True
    except ProcessLookupError:
        return False

pids = set()
try:
    pids.add(int(pidfile.read_text().strip()))
except Exception:
    pass
for cmdline in glob.glob("/proc/[0-9]*/cmdline"):
    try:
        parts = open(cmdline, "rb").read().replace(b"\0", b" ").decode(errors="ignore").split()
    except OSError:
        continue
    if (
        len(parts) >= 2
        and "python" in os.path.basename(parts[0])
        and any("siri_daemon.py" in p for p in parts)
        and "--daemon" in parts
    ):
        pids.add(int(cmdline.split("/")[2]))

for pid in pids:
    if pid <= 1 or pid == os.getpid():
        continue
    if kill(pid, signal.SIGTERM):
        for _ in range(20):
            try:
                os.kill(pid, 0)
            except ProcessLookupError:
                break
            time.sleep(0.1)
        else:
            kill(pid, signal.SIGKILL)

for suffix in (".pid", ".lock"):
    try:
        (runtime / f"shell27-siri-{os.getuid()}{suffix}").unlink()
    except FileNotFoundError:
        pass
PY
echo "  ✓ Siri sin wake word (se mantiene Type-to-Siri)"

# 7d) Drivers de video Intel: se verifica siempre y se reinstalan si faltan
#     (sólo con sudo -n; la contraseña nunca se guarda en el script).
intel_missing=()
for p in libva-utils libva-intel-driver libvdpau-va-gl intel-gpu-tools xf86-video-intel; do
    pacman -Q "$p" >/dev/null 2>&1 || intel_missing+=("$p")
done
if [ ${#intel_missing[@]} -gt 0 ]; then
    sudo -n pacman -S --needed --noconfirm "${intel_missing[@]}" >/dev/null 2>&1 \
        && echo "  ✓ drivers Intel reinstalados" \
        || echo "  ! faltan drivers Intel: ${intel_missing[*]} (instalar con sudo)"
else
    echo "  ✓ drivers Intel presentes"
fi
# Documentación de atajos y comandos: se reaplica siempre desde las copias maestras.
DOCDIR="$HOME/Escritorio/Atajos de teclado"
mkdir -p "$DOCDIR"
for doc in "$CUSTOM"/docs/*.txt "$CUSTOM"/docs/*.md; do
    [ -f "$doc" ] && install -m 644 "$doc" "$DOCDIR/$(basename "$doc")"
done
echo "  ✓ documentación de atajos y comandos presente (todas las copias maestras)"

# 7b-2) Dock sin pines duplicados/muertos: un icono por aplicación real.
python3 - "$HOME/.config/macdock/pinned.json" "$CUSTOM/settings/pinned.json" <<'PY'
import json, sys
from pathlib import Path
# Entradas que apuntan a la misma app que otro pin, o que ya no tienen .desktop.
drop = {"google-chrome", "spotify"}
for raw in sys.argv[1:]:
    p = Path(raw)
    if not p.exists():
        continue
    try:
        pins = json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        continue
    fresh = []
    seen = set()
    for pin in pins:
        if pin in drop or pin in seen:
            continue
        seen.add(pin)
        fresh.append(pin)
    if fresh != pins:
        p.write_text(json.dumps(fresh, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("  ✓ pines duplicados limpiados:", p)
PY
echo "  ✓ dock sin pines duplicados (Chrome y Spotify)"

# 8) Recargar Hyprland si estamos en una sesión viva.
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 && echo "  ✓ Hyprland recargado" || echo "  ! no se pudo recargar Hyprland"
fi

# 9) Si cambiaron QML o el entorno, reiniciar el shell para que los cambios se vean ya.
QML_FILES="$CONFIG/quickshell/shell27/panels/MacBar.qml $CONFIG/quickshell/shell27/shell.qml $CONFIG/quickshell/MacShell/MacBar.qml $CONFIG/quickshell/MacShell/shell.qml"
QML_NOW=$(sha256sum $QML_FILES 2>/dev/null | sha256sum | cut -d' ' -f1)
QML_STAMP="$CUSTOM/qml-hash.sha256"
if [ -n "$QML_NOW" ] && [ "$QML_NOW" != "$(cat "$QML_STAMP" 2>/dev/null)" ]; then
    printf '%s\n' "$QML_NOW" > "$QML_STAMP"
    RESTART_SHELL=1
    echo "  ✓ QML cambiados: se reiniciará el shell al final"
fi
if [ "$RESTART_SHELL" = 1 ] && command -v qs >/dev/null 2>&1 && pgrep -x qs >/dev/null 2>&1; then
    pkill -f "^sh $HOME/.local/bin/shell27-start" 2>/dev/null || true
    pkill -x qs 2>/dev/null || true
    sleep 2
    setsid sh "$BIN/shell27-start" shell27 >/dev/null 2>&1 < /dev/null &
    echo "  ✓ shell27 reiniciado para aplicar los cambios"
fi

# Resumen legible: se regenera al final para reflejar el estado ya aplicado.
"$BIN/shell27-estado" >/dev/null 2>&1 || true

echo "Listo: shell27 queda como shell definitivo con tus ajustes intactos."
