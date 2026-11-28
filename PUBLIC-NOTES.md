# shell27 — espejo público

Este repo es para **ver y revisar** el perfil de escritorio shell27 en CachyOS/Hyprland.
No es un instalador universal.

## Qué se dejó fuera a propósito

- `airdrop-tls/key.pem`: clave privada local de AirDrop. Nunca se publica.
- `airdrop-tls/cert.pem`: certificado ligado a esa clave; se genera en cada máquina.
- `backups/`: contiene estados antiguos con SSID, direcciones Bluetooth y rutas personales.
- `settings/`, `last-restore.log`, `__pycache__/`, `lib/*.so`, `qml-originals/`:
  estado personal, binarios compilados localmente y QML upstream.

`restore.sh` espera esos archivos en `~/.local/share/shell27-custom/`. Si clonas
este repo en otro equipo, cópialo ahí **sin** ejecutarlo hasta tener tus propios
secretos y haber revisado las rutas.

## Estado al publicar

- Doctor: **238 ✓ / 0 ✗**; el doctor verifica TLP persistente, GPU iHD/VA-API, debug de Qt off, VA-API global, Bluetooth cada 5 min, docs maestras sincronizadas, textos en español, dock sin pines duplicados y Plymouth original de CachyOS activo con el tema Apple como respaldo (sin clave guardada). Incluye `shell27-recover`: volver al perfil desde la copia local, sin internet.
- Vesktop usa Wayland nativo y flags GPU reales (wrapper + `.desktop`); Helium descodifica con iHD.
- quickshell `0.3.2-1` retenido; `0.3.2-1.1` ignorado (compilado contra Qt distinto).
- blur, sombras, animaciones, iconos macOS, GTK Tahoe y fondos 6K intactos.
- EQ real de 6 biquads, un solo sink `shell27_eq`; cambiar preset no baja el slider.
- Game Mode: `performance` dentro del juego, HWP equilibrado al salir.
- Sin `thermald`, sin `power-profiles-daemon`, sin tocar discos ni arranque.

El SSID del README se sustituyó por `TU-WIFI` y las direcciones por `XX:..`.
