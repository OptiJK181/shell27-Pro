#!/usr/bin/env bash
# Comprobación silenciosa del EQ tras arrancar. Sólo avisa si algo falla.
out=$("$HOME/.local/bin/shell27-eq-ctl" check 2>&1)
rc=$?
printf '%s\n' "$out"
if [ "$rc" -ne 0 ] && command -v notify-send >/dev/null 2>&1; then
    notify-send -u critical -a shell27 "shell27: revisa el audio" "$out" >/dev/null 2>&1 || true
fi
exit "$rc"
