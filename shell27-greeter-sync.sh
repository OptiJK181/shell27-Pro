#!/bin/sh
# shell27-greeter-sync: mantiene el login screen (greetd -> MacGreeter) igual que shell27.
# El greeter lee /var/lib/macshell-greeter/users/<usuario>, y MacShell ya sabe copiar
# ahí el wallpaper/reloj/nombre/idioma/teclado desde ~/.config/macbar/settings.json.
# No toca /etc ni el display manager: sólo regenera los datos visibles del greeter.
set -u
LOG="${XDG_STATE_HOME:-$HOME/.local/state}/shell27/greeter-sync.log"
mkdir -p "$(dirname "$LOG")" 2>/dev/null || true
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG" 2>/dev/null | tr -d ' ')" -gt 65536 ]; then
    mv -f "$LOG" "$LOG.old" 2>/dev/null || true
fi

SYNC=""
for c in /usr/local/bin/macshell-greeter-sync \
         "$HOME/.local/bin/macshell-greeter-sync" \
         "$HOME/.local/share/macshell/bin/macshell-greeter-sync"; do
    [ -x "$c" ] && { SYNC="$c"; break; }
done

# Debounce: el path unit puede notificar el mismo cambio varias veces en un
# segundo. Sin esto, el service se dispara en ráfaga y acaba en start-limit-hit.
STAMP="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/shell27-greeter-sync.last"
NOW=$(date +%s)
LAST=0
[ -f "$STAMP" ] && LAST=$(cat "$STAMP" 2>/dev/null || printf '0')
case "$LAST" in ''|*[!0-9]*) LAST=0 ;; esac
if [ $((NOW - LAST)) -lt 2 ]; then
    exit 0
fi

if [ -n "$SYNC" ] && "$SYNC" --quiet >>"$LOG" 2>&1; then
    printf '%s\n' "$NOW" > "$STAMP" 2>/dev/null || true
    printf '%s ok\n' "$(date '+%F %T')" >>"$LOG"
    exit 0
fi

printf '%s sin sync del greeter (macshell-greeter-sync no disponible o falló)\n' "$(date '+%F %T')" >>"$LOG"
exit 1
