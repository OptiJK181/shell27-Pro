#!/usr/bin/env bash
# Goldberg mode — showcase privado y reversible para la sesión de shell27.
# Se activa y desactiva con: Goldberg / goldberg / GOLDBERG (o Super+Alt+G).
# Sólo afecta a esta sesión: no vigila a nadie, no instala nada y no toca /etc.
# Los cambios los aplica el propio shell por IPC (target "goldberg"); los JSON
# los persiste Quickshell, así que no hay carreras ni reescrituras a mano.
set -euo pipefail

CUSTOM="$HOME/.local/share/shell27-custom"
STATE_DIR="$CUSTOM/goldberg"
RUNTIME="$HOME/.local/state/shell27/goldberg"
STATE="$RUNTIME/state.json"
TIMER="$RUNTIME/timer.json"
PIDS="$RUNTIME/pids"
SELF="$HOME/.local/bin/goldberg"
HELIUM="/opt/helium-browser-bin/helium"
BAR="$HOME/.config/macbar/settings.json"
DOCK="$HOME/.config/macdock/settings.json"
BLACK="$STATE_DIR/black.png"
SHOWCASE="$STATE_DIR/showcase.html"

log() { printf '%s\n' "$*"; }
ipc() { qs -c shell27 ipc call "$@" >/dev/null 2>&1 || true; }
jsonval() {
    python3 -c 'import json,sys; v=json.load(open(sys.argv[1],encoding="utf-8")).get(sys.argv[2]); print("1" if v is True else ("0" if v is False else (v or "")))' "$1" "$2"
}
saved_val() { jsonval "$STATE" "$1"; }
bool() { [ "$1" = 1 ] && printf true || printf false; }

timer_cancel() {
    [ -f "$TIMER" ] || return 0
    local pid
    pid=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1],encoding="utf-8")).get("pid",""))' "$TIMER" 2>/dev/null || true)
    if [ -n "$pid" ] && [ "$pid" != "$$" ] && kill -0 "$pid" >/dev/null 2>&1; then
        kill -TERM "$pid" >/dev/null 2>&1 || true
        sleep 0.2
        kill -KILL "$pid" >/dev/null 2>&1 || true
    fi
    rm -f "$TIMER"
}

timer_start() {
    [ -f "$STATE" ] || { log "Goldberg mode no está activo."; exit 1; }
    local min="${1:-}"
    if [ -z "$min" ] || [ "$min" = off ] || [ "$min" = cancel ]; then
        timer_cancel
        log "Temporizador de Goldberg cancelado."
        return 0
    fi
    case "$min" in
        *[!0-9]*) log "Uso: Goldberg timer <minutos> | off"; exit 2 ;;
    esac
    if [ "$min" -lt 1 ] || [ "$min" -gt 1440 ]; then
        log "El temporizador debe estar entre 1 y 1440 minutos."
        exit 2
    fi
    timer_cancel
    setsid bash -c 'sleep "$1"; exec "$2" disable --from-timer' _ "$((min * 60))" "$SELF" \
        >/dev/null 2>&1 </dev/null &
    local pid=$!
    python3 - "$TIMER" "$pid" "$min" <<'PY'
import json, sys, time
with open(sys.argv[1], "w", encoding="utf-8") as f:
    json.dump({"pid": int(sys.argv[2]), "minutes": int(sys.argv[3]),
               "end": time.time() + int(sys.argv[3]) * 60}, f, indent=2)
    f.write("\n")
PY
    log "Goldberg se apagará solo en $min min (Goldberg status)."
}

timer_info() {
    [ -f "$TIMER" ] || return 0
    python3 - "$TIMER" <<'PY'
import json, sys, time
d = json.load(open(sys.argv[1], encoding="utf-8"))
left = max(0, int(round((d.get("end", 0) - time.time()) / 60)))
print(f"  apagado automático: en {left} min")
PY
}

enable() {
    if [ -f "$STATE" ]; then
        log "Goldberg mode ya está activo (Goldberg status)."
        exit 0
    fi
    mkdir -p "$RUNTIME"
    [ -f "$BLACK" ] || magick -size 1920x1080 xc:'#000000' "$BLACK"

    # Guardar exactamente el estado previo para poder volver a él.
    python3 - "$BAR" "$DOCK" "$STATE" <<'PY'
import json, sys
bar = json.load(open(sys.argv[1], encoding="utf-8"))
dock = json.load(open(sys.argv[2], encoding="utf-8"))
saved = {
    "barEnabled": bar.get("barEnabled", True),
    "dockEnabled": dock.get("dockEnabled", True),
    "spotlightEnabled": bar.get("spotlightEnabled", True),
    "ccEnabled": bar.get("ccEnabled", True),
    "notifDnd": bar.get("notifDnd", True),
    "notificationsEnabled": bar.get("notificationsEnabled", True),
    "screenshotNotify": bar.get("screenshotNotify", True),
    "widgetsVisible": dock.get("desktopWidgetsVisible", True),
    "wallpaperPath": bar.get("wallpaperPath") or dock.get("wallpaperPath") or "",
}
with open(sys.argv[3], "w", encoding="utf-8") as f:
    json.dump(saved, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY

    # El shell oculta barra (incluidas sus capas), dock, widgets y notificaciones.
    ipc goldberg on
    ipc wallpapers set "$BLACK"

    # Helium aislado con perfil temporal; se cierra sin tocar el navegador normal.
    local profile="$RUNTIME/helium-profile"
    mkdir -p "$profile"
    if [ -x "$HELIUM" ]; then
        # setsid da al navegador su propio grupo de procesos: se cierra entero al salir.
        setsid "$HELIUM" --user-data-dir="$profile" --incognito --no-first-run \
            --new-window "file://$SHOWCASE" >"$RUNTIME/helium.log" 2>&1 </dev/null &
        printf '%s\n' "$!" >> "$PIDS"
    fi
    log "Goldberg mode activo: barra, dock, widgets y notificaciones ocultos; fondo negro y Helium incógnito aislado."
    log "Para volver: Goldberg (o Super+Alt+G). Opcional: Goldberg timer 30."
}

disable() {
    if [ ! -f "$STATE" ]; then
        log "Goldberg mode no está activo."
        exit 0
    fi
    local from_timer=0
    [ "${1:-}" = "--from-timer" ] && from_timer=1

    # Restaurar todo por IPC; Quickshell persiste los valores en sus JSON.
    ipc goldberg restore \
        "$(bool "$(saved_val barEnabled)")" \
        "$(bool "$(saved_val dockEnabled)")" \
        "$(bool "$(saved_val spotlightEnabled)")" \
        "$(bool "$(saved_val ccEnabled)")" \
        "$(bool "$(saved_val notificationsEnabled)")" \
        "$(bool "$(saved_val notifDnd)")" \
        "$(bool "$(saved_val screenshotNotify)")" \
        "$(bool "$(saved_val widgetsVisible)")"
    local wp; wp="$(saved_val wallpaperPath)"
    [ -n "$wp" ] && [ -f "$wp" ] && ipc wallpapers set "$wp"
    sleep 2

    local profile="$RUNTIME/helium-profile"
    if [ -f "$PIDS" ]; then
        while IFS= read -r p; do
            [ -n "$p" ] && kill -TERM -- "-$p" >/dev/null 2>&1 || true
        done < "$PIDS"
        sleep 1
        while IFS= read -r p; do
            [ -n "$p" ] && kill -0 -- "-$p" >/dev/null 2>&1 && kill -KILL -- "-$p" >/dev/null 2>&1 || true
        done < "$PIDS"
        rm -f "$PIDS"
    fi
    rm -rf "$profile" 2>/dev/null || true
    if [ "$from_timer" = 1 ]; then
        rm -f "$TIMER"
    else
        timer_cancel
    fi
    rm -f "$STATE"
    log "Goldberg mode desactivado: barra, dock, widgets, notificaciones y fondo originales restaurados."
}

status() {
    if [ -f "$STATE" ]; then
        log "Goldberg mode: ACTIVO"
        python3 - "$STATE" <<'PY'
import json, sys
s = json.load(open(sys.argv[1], encoding="utf-8"))
print("  fondo original:", s.get("wallpaperPath") or "(ninguno)")
print("  barra original:", s.get("barEnabled"))
PY
        timer_info
    else
        log "Goldberg mode: inactivo"
        timer_info
    fi
}

apps() {
    log "Apps seguras del showcase (lanzadores 'Goldberg · ...'):"
    for f in "$HOME/.local/share/applications"/goldberg-*.desktop; do
        [ -f "$f" ] || continue
        grep -m1 '^Name=' "$f" | cut -d= -f2-
    done
}

case "${1:-toggle}" in
    enable|on)    enable ;;
    disable|off)  disable "${2:-}" ;;
    toggle)       if [ -f "$STATE" ]; then disable; else enable; fi ;;
    status)       status ;;
    apps)         apps ;;
    timer)        timer_start "${2:-}" ;;
    *) log "Uso: goldberg [enable|disable|toggle|status|apps|timer <min|off>]"; exit 2 ;;
esac
