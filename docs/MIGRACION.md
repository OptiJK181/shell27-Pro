# Mudanza shell27 → MacShell Tahoe (rama `super-tahoe`)

## Objetivo

Mantener `shell27` como perfil diario protegido mientras se construye una base
Tahoe funcional y separable. La mudanza no reemplaza nada por defecto: todo
vive en un nombre de config propio (`MacShellTahoe27`) y se enciende a mano.

## Decisiones

- **Base:** `vsoultann/MacShell` rama `tahoe`, commit `dda7306`, importada en
  `upstream-macshell/`. Es la joya entre los 46 forks: Finder, Photos, App
  Store, Recordatorios, Reloj, Ajustes, iconos de escritorio, AirDrop
  LocalSend, hotspot, MacLock y modo sandbox.
- **Aislamiento:** `~/.config/quickshell/MacShellTahoe27`,
  `~/.config/tahoe27`, `~/.local/share/tahoe27`. El config diario
  `MacShell`/`MacLock`, greetd, Plymouth, Limine, CachyOS, discos y TLP no se
  tocan.
- **Arranque:** `tahoe27-ctl on` lanza `qs -c MacShellTahoe27` con el env del
  perfil e inyecta los atajos con `hyprctl eval` en caliente. No se edita
  `hyprland.lua` ni se recarga la configuración.
- **Apagado:** `tahoe27-ctl off` mata sólo ese proceso, quita los atajos
  inyectados y repone los tres que ya existían (`Super+E`, `Super+B`,
  `Super+G`). Sin reboot.
- **Fuente única de verdad:** `scripts/patch-tahoe.py` y
  `scripts/super-install`. Cualquier cambio del perfil debe caer en esos
  archivos y tener su check en `scripts/super-doctor`. Los originales quedan
  en `~/.config/quickshell/MacShellTahoe27.original` para comparar.

## Parches aplicados

| Área | Acción |
|---|---|
| `MacBar.qml` | Alias de Apple Music neutralizado; `powerprofilesctl` con fallback a `platform_profile` cuando no existe; panel EQ con `shell27-eq-ctl`. |
| `MacDock.qml` | Apple Music/Cider fuera de pins, alias y migración; `typeToSiri(text)` sin wake word ni micrófono. |
| `shell.qml` | IPC nuevos `eco`, `goldberg`, `tahoe27ui` y `siri`, sumados a los de MacShell; `gaming` intacto. |
| `MacLock/shell.qml` | `target: "maclock"`, coherente con `session/scripts/maclock.sh`. |
| `AirDrop.qml` + helper | Ruta aislada, `protocol: https`, certificado y log en `~/.local/share/tahoe27`; mTLS heredado de la base. |
| `env` | Iconos `MacOS-Like-Dark`, VA-API `iHD`, menos ruido Qt y `MALLOC_ARENA_MAX=2`. |

## Checks

```sh
tahoe27-doctor
```

- Apagado: **40 ✓ / 0 ✗**.
- Encendido: **42 ✓ / 0 ✗** (verifica además los tres atajos inyectados).
- `hyprctl configerrors` vacío; `qs -c MacShellTahoe27 ipc show` expone los
  targets nuevos y todos los de MacShell.

El doctor es de lectura: no instala, no reinicia servicios y no escribe en la
sesión diaria.

## No portado a propósito

- El daemon completo de Siri con wake word y escucha continua: contradice la
  regla del perfil. Queda sólo Type-to-Siri de una sola pregunta.
- El clon `shell27-finder`: Tahoe usa Dolphin como Finder.
- `thermald`, `power-profiles-daemon`, Easy Effects y reglas de firewall para
  AirDrop: no se activan ni se instalan.
- `--use-bundled-hyprland`, `--auto-update`, `--enable-sddm`, `--gui`,
  `--low-power`: bloqueados por diseño; el instalador del fork no se corre.
- Iconos, fuentes, fondos, Plymouth y greetd: se conservan los del equipo; no
  hay razón para duplicarlos en el sandbox.
- Timers/systemd del perfil: la prueba es aislada y no instala unidades.

## Riesgo conocido

El fork puede tirar `wl_display#1: error 0: invalid object NNN` con captura en
vivo y ventanas que se abren/cierran rápido. Si aparece, apagar con
`tahoe27-ctl off` deja la sesión como estaba; no hace falta reiniciar. La
mitigación pendiente sería desactivar `glassRealtime` y live capture en el
config aislado.

## Publicación

Sólo se publica esta rama cuando el doctor pasa en los dos estados. `main` se
mantiene como espejo protegido del perfil actual.
