#!/usr/bin/env bash
# Alinea el tema GTK con el modo del shell (oscuro por omisión).
# Los iconos se mantienen MacOS-Like-Dark: es parte del perfil protegido.
set -eu

mode="${1:-dark}"
case "$mode" in
    dark)
        gtk_theme="MacTahoe-Dark"
        scheme="prefer-dark"
        prefer_dark=1
        css="gtk-Dark.css"
        ;;
    light)
        gtk_theme="MacTahoe-Light"
        scheme="prefer-light"
        prefer_dark=0
        css="gtk-Light.css"
        ;;
    *)
        mode="dark"
        gtk_theme="MacTahoe-Dark"
        scheme="prefer-dark"
        prefer_dark=1
        css="gtk-Dark.css"
        ;;
esac

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
for ini in "$CONFIG/gtk-3.0/settings.ini" "$CONFIG/gtk-4.0/settings.ini"; do
    [ -f "$ini" ] || continue
    if grep -q '^gtk-theme-name=' "$ini"; then
        sed -i "s/^gtk-theme-name *=.*/gtk-theme-name=$gtk_theme/" "$ini"
    else
        printf '\ngtk-theme-name=%s\n' "$gtk_theme" >> "$ini"
    fi
    if grep -q '^gtk-application-prefer-dark-theme=' "$ini"; then
        sed -i "s/^gtk-application-prefer-dark-theme *=.*/gtk-application-prefer-dark-theme=$prefer_dark/" "$ini"
    else
        printf 'gtk-application-prefer-dark-theme=%s\n' "$prefer_dark" >> "$ini"
    fi
done

# El override local de GTK4 puede dejar las apps oscuras aunque color-scheme diga claro.
if [ -d "$CONFIG/gtk-4.0" ] && [ -f "$CONFIG/gtk-4.0/$css" ]; then
    ln -sfn "$CONFIG/gtk-4.0/$css" "$CONFIG/gtk-4.0/gtk.css"
    ln -sfn "$CONFIG/gtk-4.0/$css" "$CONFIG/gtk-4.0/gtk-dark.css"
fi

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface icon-theme 'MacOS-Like-Dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" 2>/dev/null || true
    # color-scheme al final: MacBar lo sondea y debe ver un estado coherente.
    gsettings set org.gnome.desktop.interface color-scheme "$scheme" 2>/dev/null || true
fi

printf '%s\n' "$mode"
