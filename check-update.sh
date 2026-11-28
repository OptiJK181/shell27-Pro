#!/bin/sh
# check-update.sh — MAESTRO en shell27-custom. Lo instala restore.sh en
# ~/.config/quickshell/shell27/assets/check-update.sh, así que sobrevive a
# cualquier actualización de shell27.
#
# Busca actualizaciones de shell27 en GitHub (como el original) y añade el
# estado REAL de nuestro perfil: doctor, quickshell retenido, pendientes,
# interceptor de pacman, Bluetooth, EQ y modo gaming. Imprime UNA línea JSON:
#   {"status":"...","latest":"...","current":"...","url":"...",
#    "profile":"...","profile_ok":true/false}
# Es de SÓLO LECTURA: nunca actualiza, nunca reinicia nada y nunca pide sudo.
# Lo usa Settings → Software Update (MacBar.qml: checkForUpdates).

REPO="${SHELL27_REPO:-hnpf/shell27}"
BRANCH="${SHELL27_BRANCH:-main}"
HERE=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
ROOT=$(dirname "$HERE")
STATE="${XDG_DATA_HOME:-$HOME/.local/share}/shell27/state.env"
DOCTOR_LOG="${XDG_STATE_HOME:-$HOME/.local/state}/shell27/last-doctor.log"

# ── Perfil shell27 (todo lo que hemos añadido) ──────────────────────────────
clean() { printf '%s' "$1" | tr -d '"\\\r\n\t' | cut -c1-200; }

doctor=$(grep '^RESUMEN:' "$DOCTOR_LOG" 2>/dev/null | tail -n 1 | sed 's/^RESUMEN: //' | cut -c1-90)
doctor_ok=false
[ -n "$doctor" ] && ! printf '%s' "$doctor" | grep -qE '[1-9][0-9]* ✗' && doctor_ok=true

qs=$(pacman -Q quickshell 2>/dev/null | awk '{print $2}' | head -n 1)
qs_ok=false
[ "$qs" = "0.3.2-1" ] && qs_ok=true

pending=$(pacman -Qu 2>/dev/null | wc -l | tr -d ' ')
ignored=$(pacman -Qu 2>/dev/null | grep -c '\[ignorado\]' | tr -d ' ')

shim_ok=false
cmp -s "${XDG_DATA_HOME:-$HOME/.local/share}/shell27-custom/pacman-shim" /usr/local/bin/pacman 2>/dev/null && shim_ok=true

eq=$(timeout 3 "$HOME/.local/bin/shell27-eq-ctl" status 2>/dev/null | sed -n 's/.*"preset": "\([^"]*\)".*/\1/p' | head -n 1)
[ -n "$eq" ] || eq="sin preset"

bt_n=$(timeout 5 bluetoothctl devices Connected </dev/null 2>/dev/null | grep -c '^Device ' | tr -d ' ')
if [ "$bt_n" = "0" ] || [ -z "$bt_n" ]; then bt="sin activos (sin reintento)"; else bt="$bt_n conectado(s)"; fi

gaming=$(timeout 3 "$HOME/.local/bin/shell27-gamemode" status 2>/dev/null | head -n 1)
[ -n "$gaming" ] || gaming="off"

profile_ok=true
[ "$doctor_ok" = true ] || profile_ok=false
[ "$qs_ok" = true ] || profile_ok=false
[ "$shim_ok" = true ] || profile_ok=false

if [ "$pending" = "0" ]; then pend_txt="sin pendientes"; else pend_txt="$pending pendiente(s), $ignored ignorada(s)"; fi
if [ "$shim_ok" = true ]; then shim_txt="pacman -Syu protegido"; else shim_txt="pacman -Syu SIN proteger"; fi
profile="Perfil: ${doctor:-sin doctor} · quickshell ${qs:-?} (retenido) · $pend_txt · $shim_txt · BT $bt · EQ $eq · gaming $gaming"

out() {
    printf '{"status":"%s","latest":"%s","current":"%s","url":"%s","profile":"%s","profile_ok":%s}\n' \
        "$1" "$(clean "$2")" "$(clean "$3")" "$(clean "$4")" "$(clean "$profile")" "$profile_ok"
    exit 0
}

# ── Comprobación upstream (lógica original, sin cambios de comportamiento) ──
is_ver() { printf '%s' "$1" | grep -Eq '^v?[0-9]+(\.[0-9]+)*$'; }
max_ver() {
    best=""
    for v in "$@"; do
        is_ver "$v" || continue
        v="${v#v}"
        if [ -z "$best" ] || [ "$(printf '%s\n%s\n' "$best" "$v" | sort -V | tail -n1)" != "$best" ]; then best="$v"; fi
    done
    printf '%s' "$best"
}
about_ver() { grep -oE 'shell27 [0-9]+(\.[0-9]+)+' | head -n1 | cut -d' ' -f2; }

command -v curl >/dev/null 2>&1 || out error "" "" "https://github.com/$REPO"
CURL="curl -fsSL --retry 2 --retry-delay 1 --max-time 15"

cur=""
v1=""; v2=""
[ -f "$ROOT/VERSION" ] && v1=$(tr -d ' \t\r\n' < "$ROOT/VERSION" | cut -c1-40)
if [ -f "$ROOT/apps/AboutApp.qml" ]; then
    v2=$(about_ver < "$ROOT/apps/AboutApp.qml")
elif [ -f "$ROOT/AboutApp.qml" ]; then
    v2=$(about_ver < "$ROOT/AboutApp.qml")
fi
cur=$(max_ver "$v1" "$v2")
if ! is_ver "$cur" && [ -f "$STATE" ]; then
    cur=$(sed -n 's/^installed_version=//p' "$STATE" | head -n1 | tr -d ' \t\r')
    is_ver "$cur" || cur=$(sed -n 's/^installed=//p' "$STATE" | head -n1 | tr -d ' \t\r')
fi
is_ver "$cur" || cur=""
cur="${cur#v}"

latest=""; url="https://github.com/$REPO"
final=$($CURL -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" 2>/dev/null || true)
case "$final" in */releases/tag/*) latest="${final##*/releases/tag/}"; latest="${latest%%[?#]*}" ;; esac
if ! is_ver "$latest"; then
    latest=$($CURL -H 'Accept: application/vnd.github+json' "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
        | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
fi
if is_ver "$latest"; then
    url="https://github.com/$REPO/releases/latest"
else
    r1=""; r2=""; r3=""; r4=""
    r1=$($CURL "https://raw.githubusercontent.com/$REPO/$BRANCH/shell27/VERSION" 2>/dev/null | head -n1 | tr -d ' \t\r\n')
    r2=$($CURL "https://raw.githubusercontent.com/$REPO/$BRANCH/VERSION" 2>/dev/null | head -n1 | tr -d ' \t\r\n')
    r3=$($CURL "https://raw.githubusercontent.com/$REPO/$BRANCH/shell27/apps/AboutApp.qml" 2>/dev/null | about_ver)
    r4=$($CURL "https://raw.githubusercontent.com/$REPO/$BRANCH/AboutApp.qml" 2>/dev/null | about_ver)
    latest=$(max_ver "$r1" "$r2" "$r3" "$r4")
fi
is_ver "$latest" || out error "" "$cur" "$url"
latest="${latest#v}"

if [ -z "$cur" ]; then out available "$latest" "" "$url"; fi
newest=$(printf '%s\n%s\n' "$latest" "$cur" | sort -V | tail -n1)
if [ "$latest" != "$cur" ] && [ "$newest" = "$latest" ]; then out available "$latest" "$cur" "$url"; fi
out uptodate "$latest" "$cur" "$url"
