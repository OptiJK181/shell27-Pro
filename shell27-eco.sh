#!/bin/sh
# Modo eco/foco de shell27: baja animaciones y pausa capturas live del glass.
# No toca blur, sombras, perfil de energía, temas ni magnificación del Dock.
# on | off | status
state="${XDG_RUNTIME_DIR:-/tmp}/shell27-eco.state"
gaming="${XDG_RUNTIME_DIR:-/tmp}/shell27-gaming.state"

opt() { hyprctl getoption "$1" 2>/dev/null | awk 'NR==1 {print $2}'; }
lua_bool() { case "$1" in 1|true) echo true ;; *) echo false ;; esac; }

case "$1" in
on)
    # Game Mode es dueño de animations: activate eco sin escribir nada.
    [ -f "$gaming" ] && exit 0
    [ -f "$state" ] || printf 'anim=%s\n' "$(opt animations:enabled)" > "$state"
    hyprctl eval 'hl.config({ animations = { enabled = false } })' >/dev/null 2>&1
    ;;
off)
    [ -f "$gaming" ] && exit 0
    [ -f "$state" ] || exit 0
    . "$state"
    hyprctl eval "hl.config({ animations = { enabled = $(lua_bool "${anim:-1}") } })" >/dev/null 2>&1
    rm -f "$state"
    ;;
status)
    [ -f "$state" ] && echo on || echo off
    ;;
*)
    echo "usage: $0 on|off|status" >&2; exit 2 ;;
esac
