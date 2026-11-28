#!/usr/bin/env bash
# Recompila quickshell contra el Qt instalado cuando éste cambia.
# Uso: shell27-rebuild-quickshell [--check]
set -euo pipefail

CUSTOM="$HOME/.local/share/shell27-custom"
BUILD="$CUSTOM/quickshell"
VER_FILE="$BUILD/qt-version"
CHECK=0
[ "${1:-}" = "--check" ] && CHECK=1

current=$(pacman -Q qt6-base qt6-declarative 2>/dev/null | awk '{print $2}' | sort -u | tr '\n' ' ' | sed 's/ $//')
recorded=$(cat "$VER_FILE" 2>/dev/null || echo "")

if [ "$current" = "$recorded" ]; then
    echo "✓ quickshell ya está compilado para Qt $current"
    exit 0
fi

echo "Qt cambió: ${recorded:-desconocido} -> $current"
if [ "$CHECK" = 1 ]; then
    echo "Ejecuta: shell27-rebuild-quickshell"
    exit 2
fi

[ -f "$BUILD/PKGBUILD" ] || { echo "Falta $BUILD/PKGBUILD" >&2; exit 1; }
tmp=$(mktemp -d /tmp/opencode/quickshell-rebuild.XXXXXX)
cp "$BUILD/PKGBUILD" "$tmp/PKGBUILD"
(cd "$tmp" && makepkg -s --noconfirm)
pkg=$(find "$tmp" -maxdepth 1 -name 'quickshell-*.pkg.tar.zst' -print -quit)
[ -n "$pkg" ] || { echo "makepkg no produjo ningún paquete" >&2; exit 1; }
sudo pacman -U --noconfirm --overwrite '*' "$pkg"
printf '%s\n' "$current" > "$VER_FILE"
rm -rf "$tmp"
echo "✓ quickshell recompilado para Qt $current"
echo "  Si el shell muestra el aviso de versión, reinicia la sesión o ejecuta shell27-restore."
