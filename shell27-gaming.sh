#!/bin/sh
# shell27 Game Mode (Super+G): libera CPU/GPU para juegos y devuelve todo al salir.
#   shell27-gaming.sh on | off | status
#
# Optimización aplicada (sólo mientras el modo está activo):
#   - blur, sombras y atenuación de ventanas inactivas OFF (un solo eval atómico)
#   - animaciones del compositor OFF
#   - mpvpaper en SIGSTOP: el fondo animado deja de decodizar vídeo
#   - GameMode de Feral registra el juego (gobernador performance + ioprio;
#     al salir vuelve al HWP equilibrado de TLP, sin power-profiles-daemon)
#   - el shell deja las capturas live y el Liquid Glass en espera (lo hace MacBar.qml)
# Nada de esto reinicia PipeWire, Hyprland ni el equipo. Al salir se restaura lo guardado.
set -u

state="${XDG_RUNTIME_DIR:-/tmp}/shell27-gaming.state"
gamemode="$HOME/.local/bin/shell27-gamemode"
lock="${XDG_RUNTIME_DIR:-/tmp}/shell27-gaming.lock"

opt() { hyprctl getoption "$1" 2>/dev/null | awk 'NR==1 {print $2}'; }
lua_bool() { case "$1" in 1|true) echo true ;; *) echo false ;; esac; }

case "${1:-}" in
status)
    [ -f "$state" ] && echo on || echo off
    "$gamemode" status
    exit 0
    ;;
on)
    exec 9>"$lock" 2>/dev/null || true
    if command -v flock >/dev/null 2>&1; then
        flock -n 9 || exit 0
    fi
    if [ ! -f "$state" ]; then
        {
            echo "blur=$(opt decoration:blur:enabled)"
            echo "shadow=$(opt decoration:shadow:enabled)"
            echo "anim=$(opt animations:enabled)"
            echo "dim=$(opt decoration:dim_inactive)"
        } > "$state"
    elif ! grep -q '^dim=' "$state"; then
        # Estado creado antes de optimizar dim: se migra sin perder el resto.
        echo "dim=$(opt decoration:dim_inactive)" >> "$state"
    fi
    # Un único eval: menos viajes IPC y ningún frame con estados a medias.
    hyprctl eval 'hl.config({ decoration = { blur = { enabled = false }, shadow = { enabled = false }, dim_inactive = false }, animations = { enabled = false } })' >/dev/null 2>&1
    if pgrep -x mpvpaper >/dev/null 2>&1; then
        pkill -STOP -x mpvpaper 2>/dev/null || true
    fi
    "$gamemode" on 9>&-
    ;;
off)
    exec 9>"$lock" 2>/dev/null || true
    if command -v flock >/dev/null 2>&1; then
        flock -n 9 || exit 0
    fi
    "$gamemode" off 9>&-
    [ -f "$state" ] || exit 0
    . "$state"
    hyprctl eval "hl.config({ decoration = { blur = { enabled = $(lua_bool "${blur:-1}") }, shadow = { enabled = $(lua_bool "${shadow:-1}") }, dim_inactive = $(lua_bool "${dim:-false}") }, animations = { enabled = $(lua_bool "${anim:-1}") } })" >/dev/null 2>&1
    pkill -CONT -x mpvpaper 2>/dev/null || true
    rm -f "$state"
    ;;
*)
    echo "usage: $0 on|off|status" >&2
    exit 2
    ;;
esac
