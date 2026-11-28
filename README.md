# shell27-Pro · rama `super-tahoe`

Mudanza funcional de nuestro perfil a la base **MacShell Tahoe** (`vsoultann/MacShell`,
rama `tahoe`, commit `dda7306`), hecha como una migración real tipo X11 → Wayland:
no es un bookmark ni un repo de adorno.

## Estado

- **Rama:** `super-tahoe` (experimental). `main` queda intacto en `87547f0`.
- **Base importada:** `upstream-macshell/` (175 archivos, 59 QML, sólo lectura).
- **Instalación aislada:** `~/.config/quickshell/MacShellTahoe27`. El shell diario
  `~/.config/quickshell/MacLock`/`MacShell`, greetd, Plymouth, TLP y Limine no se tocan.
- **Checks:** `40 ✓ / 0 ✗` apagado, `42 ✓ / 0 ✗` encendido (atajos inyectados).
- **Sesión diaria:** intacta. Esta rama no se activa sola.

## Instalar en modo aislado

```sh
cd ~/Escritorio/shell27-super-tahoe
./scripts/super-install install     # copia QML, aplica parches, crea ajustes separados
tahoe27-ctl on                      # arranca qs -c MacShellTahoe27 e inyecta atajos
tahoe27-doctor                      # verifica todo sin modificar nada
tahoe27-ctl off                     # apaga y restaura los atajos originales
```

No usa `sudo`, `systemd`, `--deps`, `--session`, `--defaults`, `--apply`,
`--icons`, `--fonts`, `--wallpapers`, `--hotspot` ni `--airdrop` del installer
del fork. No reinicia la PC ni PipeWire.

## Atajos mientras `tahoe27-ctl on`

| Atajo | Acción |
|---|---|
| `Super+E` | Thunar |
| `Super+Shift+E` | eco de prueba (`/tmp/tahoe27-echo.txt`) |
| `Super+G` | Game Mode de MacShell (`ipc call gaming toggle`) |
| `Super+B` | Helium |
| `Super+Alt+B` | mostrar/ocultar barra (`ipc call tahoe27ui bar`) |
| `Super+Alt+G` | Goldberg |

Al apagar se restauran `Super+E`, `Super+B` y `Super+G` a como estaban en
`hyprland.lua`, sin `hyprctl reload` ni cierre de sesión.

## Lo que se portó

- **Env:** `QS_ICON_THEME=MacOS-Like-Dark`, `LIBVA_DRIVER_NAME=iHD`, `VDPAU_DRIVER=va_gl`,
  `MALLOC_ARENA_MAX=2`, `QT_LOGGING_RULES`, en `~/.config/tahoe27/env`.
- **Ajustes separados:** `~/.config/tahoe27/{macbar,macdock,macwidgets,macshell}`;
  se copian los actuales sólo si no existen. No se sobrescribe la sesión diaria.
- **IPC nuevos:** `eco`, `goldberg`, `tahoe27ui` (barra/dock) y `siri`. `gaming`
  y `glass` de MacShell quedan intactos, sin duplicarlos.
- **EQ:** panel en `MacBar.qml` que consulta y fija presets con
  `shell27-eq-ctl` (6 biquads nativos, sink `shell27_eq`, sin EasyEffects).
- **Siri:** `tahoe27-siri-type`, una sola pregunta escrita; sin wake word, sin
  micrófono continuo y sin daemon. Lee la clave, si existe, de un config del
  usuario; nunca la guarda en scripts ni en el repo.
- **AirDrop:** helper aislado en `~/.local/share/tahoe27/scripts/`, identidad
  TLS propia en `~/.local/share/tahoe27/airdrop`, anuncio `https` y mTLS de la
  base. No toca el puerto ni la identidad del perfil diario.
- **Lock:** `MacLock` con `target: "maclock"`, coherente con `maclock.sh`.
- **Apple Music/Cider:** desactivado en pins, alias y migración del Dock.
- **TLP:** intacto; `powerprofilesctl` se usa sólo si existe, si no se lee
  `platform_profile`. `power-profiles-daemon` sigue enmascarado.
- **Doctor:** `tahoe27-doctor` verifica base, perfil, parches, equipo y sesión.

## Principios de la mudanza

1. Mantener el escritorio funcional al final, con doctor/checks equivalentes.
2. No guardar la contraseña de sudo, tokens ni secretos en ningún archivo.
3. No tocar discos, Limine, CachyOS, Plymouth original ni el display manager.
4. TLP sigue al mando; `power-profiles-daemon` queda enmascarado.
5. Quickshell permanece en `0.3.2-1`.
6. Todo cambio va en un script maestro y se verifica en el doctor de la rama.

## Estructura

```text
upstream-macshell/   base Tahoe importada (sólo lectura)
custom/              copia pública del maestro del perfil
scripts/             super-install, patch-tahoe.py, tahoe27-ctl, super-doctor
docs/                documentación de la mudanza
```

Detalle completo en `docs/MIGRACION.md`.
