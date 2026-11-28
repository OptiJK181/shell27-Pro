#!/usr/bin/env bash
# Botón de pánico: vuelve al punto estable guardado el 26-nov-2026.
# No toca discos, Limine ni CachyOS: sólo la configuración del escritorio.
set -euo pipefail

BK="$HOME/.local/share/shell27-custom/backups/estable-20261126"
if [ ! -d "$BK" ]; then
    echo "No encuentro la copia estable: $BK" >&2
    exit 1
fi

echo "Restaurando la configuración estable (barra, iconos, EQ, Siri, atajos)..."
while IFS= read -r rel; do
    [ -z "$rel" ] && continue
    [ -f "$BK/$rel" ] || continue
    mkdir -p "$HOME/$(dirname "$rel")"
    cp -a "$BK/$rel" "$HOME/$rel"
done < <(cd "$BK" && find . -type f | sed 's|^\./||' | sort)

echo "Reaplicando parches y servicios..."
if ! "$HOME/.local/share/shell27-custom/restore.sh" >/dev/null 2>&1; then
    echo "  ! restore.sh tuvo un problema; revisa ~/.local/share/shell27-custom/last-restore.log" >&2
fi

# Reinicio forzado: si el shell tenía la barra apagada en memoria, copiar el
# archivo no basta; al reiniciar lee el valor restaurado y reconstruye las capas.
if pgrep -x qs >/dev/null 2>&1; then
    pkill -x qs 2>/dev/null || true
    sleep 2
    setsid "$HOME/.local/bin/shell27-start" shell27 >/dev/null 2>&1 < /dev/null &
    echo "  ✓ shell reiniciado para sincronizar la barra"
fi

echo "Comprobando..."
"$HOME/.local/bin/shell27-install" --doctor 2>&1 | grep -E 'Everything looks good|✗' || true
echo "Listo. Si la barra sigue rara, cierra sesión y vuelve a entrar."
