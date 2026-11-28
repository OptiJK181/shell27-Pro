# shell27 — perfil definitivo y protegido

<div align="center">

<img src="assets/linux-logo.png" width="96" alt="Mac mini">

**Hyprland con alma macOS · CachyOS · actualizaciones protegidas**

[![shell27](https://img.shields.io/badge/shell27-0.5.7-000000?style=for-the-badge&logo=apple&logoColor=F5F5F5)](https://github.com/OptiJK181/shell27-Pro)
[![doctor](https://img.shields.io/badge/doctor-238%20%E2%9C%93-34C759?style=for-the-badge)](https://github.com/OptiJK181/shell27-Pro)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.57.2-2A9D8F?style=for-the-badge)](https://hyprland.org/)
[![quickshell](https://img.shields.io/badge/quickshell-0.3.2--1-4A90E2?style=for-the-badge)](https://github.com/OptiJK181/shell27-Pro)

</div>

---

`hnpf/shell27` reemplaza a `0-ss/MacShell` como shell del escritorio. MacShell queda
instalado sólo como respaldo; **no se inicia** y su timer de actualización está desactivado.

## Qué se conservó de la configuración anterior

- Vesktop se abre solo al iniciar Hyprland.
- `Super + W` y `Ctrl + Alt + W` abren la galería de wallpapers.
- `Super + Shift + S / R / T / C / W` del rice showcase (captura, vídeo, terminal, paleta, wallpaper).
- Regla `no_auto_hdr` para Helium (YouTube a pantalla completa sin aviso de 10 bits).
- Barra superior **nítida**: se eliminó el `layer_rule` de blur extra sobre `macbarbg`.
- Ajustes visuales de `~/.config/macbar`, `~/.config/macdock` y `~/.config/macwidgets`
  (mismas rutas que usaba MacShell).
- Lock screen: `shell27-lock`, también en el hook `before_sleep_cmd` de Hypridle.
- TLP, fastfetch con `Apple_small`, kitty con Monocraft, Spicetify/Ryotunes y el resto del rice.

## Personalización tipo Apple

Todo se reaplica desde `restore.sh` y se verifica en `shell27-install --doctor`.
Es un escritorio macOS-like en Linux: **no es Hackintosh** y no toca discos,
Limine ni CachyOS.

| Capa | Ajuste | Resultado |
|---|---|---|
| Iconos | `MacOS-Like-Dark` + `QS_ICON_THEME` | carpetas azules con sonrisa, mismos iconos en shell y apps |
| GTK | `MacTahoe-Dark` / `MacTahoe-Light` vía `shell27-gtk-sync.sh` | las apps GTK siguen el modo claro/oscuro del shell |
| Fondo | `26-Tahoe-Dark-4K.png` / `26-Tahoe-Light-4K.png` | par automático Day/Night; los originales 6K siguen intactos |
| Barra y dock | `macbar` / `macdock`, magnificación conservada | barra superior nítida y dock estilo macOS |
| Finder | `shell27-finder.desktop` fijado junto a Thunar | vista Finder integrada; `Super+E` sigue abriendo Thunar |
| Siri | Type-to-Siri, `wake_word_enabled: false` | responde por teclado, sin «Hey Siri» ni micrófono continuo |
| AirDrop | HTTPS/TLS local compatible con LocalSend 1.17+ | anuncio y recepción cifrados, sin daemon ruidoso |
| Login | `greetd` → MacGreeter sincronizado | la pantalla de entrada muestra el mismo fondo y modo |
| Arranque | Plymouth original de CachyOS (`cachyos-bootanimation`) | como estaba; tema Apple guardado como respaldo y alternable con `shell27-plymouth-apply` |
| Recuperación | `shell27-recover` | reinstala desde la copia local, sin red, y termina con el doctor |
| Sonido | 6 biquads nativos, un solo sink `shell27_eq` | presets reales; cambiar de preset **no baja el slider** |
| Cristal | blur, sombras, glass y animaciones intactos | motion blur `enabled=false`, `samples=7`: estética sin rastro |
| GPU | VA-API iHD + rasterizado/zero-copy en Helium, Spotify y Vesktop | vídeo y scroll por hardware; Vesktop en Wayland nativo, sin tocar tema |
| Sistema | debug de Qt off, `LIBVA_DRIVER_NAME=iHD` y Bluetooth cada 5 min | menos I/O y despiertos; mismo render, mismo tema y sin reintentos de Bluetooth |
| Gaming | `Super+G` pausa blur/animaciones y las devuelve | rendimiento temporal sin cambiar tema ni iconos |
| Energía | TLP + HWP `balance_performance`, turbo y 4.8 GHz intactos | menos throttling, sin `thermald` ni `power-profiles-daemon` |

Atajos de tu agrado: `Super+B` Helium, `Super+Alt+B` barra,
`Super+Alt+G` Goldberg, `Super+E` Thunar, `Super+Shift+E` eco y
`Super+G` Game Mode. El listado completo vive en
`~/Escritorio/Atajos de teclado/Comandos - shell27.txt`.

## Archivos propios (el updater no los escribe)

| Archivo | Contenido |
|---|---|
| `~/.config/hypr/shell27-custom.lua` | Módulo de arranque y atajos. Tiene `Super + W` y **no** tiene `Super + Shift + R` (ese atajo es del grabador). |
| `~/.local/share/shell27-custom/shell27-custom.lua` | Copia maestra del módulo anterior. |
| `~/.local/share/shell27-custom/settings/*.json` | Copias maestras de la estética (barra, dock, pinned, widgets). |
| `~/.local/share/shell27-custom/restore.sh` | Repara y reaplica todos los ajustes. |
| `~/.local/share/shell27-custom/shell27-install.guard` | Envoltorio seguro del instalador. |

`~/.config/hypr/hyprland.lua` carga `require("shell27-custom")`. El instalador original
podría crear `~/.config/hypr/shell27.lua`, pero ese archivo **no se usa**.

## Actualizar sin romper nada

```bash
shell27-install          # menú / instalación completa, con protecciones activas
shell27-update           # actualización rápida (equivalente a shell27-install --update)
```

El envoltorio:

1. Bloquea `--use-bundled-hyprland`, `--auto-update`, `--enable-sddm` y `--gui`.
2. Fuerza `--no-autostart --no-rules --no-services --no-auto-update --no-gui --yes`.
3. Ejecuta el instalador original de `hnpf/shell27`.
4. Llama a `restore.sh`, que reaplica el módulo, la barra nítida, los atajos, el lock y los ajustes.
5. Vuelve a instalar los envoltorios aunque el instalador haya recreado sus symlinks.

Reparar sin actualizar:

```bash
shell27-restore
```

Registro de la última reparación: `~/.local/share/shell27-custom/last-restore.log`.

## Volver atrás (sólo si algo sale muy mal)

1. Editar `~/.config/hypr/hyprland.lua`: cambiar `require("shell27-custom")` por `require("macshell")`.
2. `hyprctl reload`.
3. `qs kill -c shell27` y `sh ~/.local/bin/macshell-start`.
4. Restaurar el lock en `~/.config/hypr/hypridle.conf` con la ruta de `MacLock`.

Backup completo previo a la migración:
`/home/drew/.local/share/rice-showcase/backups/pre-shell27-20261126-130903`.
Snapshot de Snapper: `pre-shell27-migration-2026-11-26` (#56).

## Arreglos finales (26 nov 2026)

- **Quickshell recompilado**: el paquete de CachyOS estaba compilado contra Qt 6.12.0 mientras
  el sistema usa 6.12.1; eso producía el aviso de crash y un crash real al reiniciar el shell.
  Se reconstruyó `quickshell 0.3.2-1` desde ABS contra el Qt actual y se instaló con
  `pacman -U --overwrite '*'`. El paquete quedó fijado con `IgnorePkg = quickshell` en
  `/etc/pacman.conf` (backup: `/etc/pacman.conf.bak-quickshell-2026-11-26`) para que un
  `pacman -Syu` no vuelva a instalar el binario viejo.
- **Warnings QML corregidos**: `patch-qml.py` arregla FinderApp (anclas y `single.kind`),
  WindowBar (`winBarWantsGeo` y booleanos), Installer (`material`) y MacBar (`ui.pop`).
  `restore.sh` lo reaplica después de cada actualización; los originales están en
  `qml-originals/`.
- **Warning de screencopy silenciado**: `QT_LOGGING_RULES` en `~/.config/shell27/env`
  desactiva sólo esa categoría de log; no cambia el comportamiento del glass.
- **Logs limpios**: tras reiniciar, `shell27.log` sólo muestra `Configuration Loaded` y
  mensajes `DEBUG` normales; no hay `WARN`, `ERROR` ni crashes.
- `~/.local/share/shell27-custom/settings/*.json` se actualizó con los valores finales
  aprobados (glassLiquid 2.3 / glassBlur 2) para que las próximas restauraciones no
  cambien el aspecto.

La única línea informativa que queda es `Failed to open VDPAU backend libvdpau_nvidia.so`,
emitida por FFmpeg al sondear aceleración por hardware (no hay GPU NVIDIA). No es un error
de shell27 y no afecta al escritorio.

## Auditoría y optimización (27 nov 2026)

- **Avisos Lua de Finder/AirDrop corregidos**: `patch-qml.py` escapa barras y comillas
  antes de construir los selectores `title:^(...)$`, así que `hl.dsp.window.float` ya no
  reporta `invalid escape sequence`. Aplica también a Siri, MacDock y About.
- **`ReferenceError: root is not defined`** en la celda de aplicaciones de MacBar resuelto
  con un guarda `typeof root !== "undefined"`, sin cambiar el dibujo ni la animación.
- **ShaderEffect limpio**: `BatteryWidget.qml` y `SystemMonitorWidget.qml` declaran
  `flatInner`/`ringW` con los valores por defecto del shader; desaparecen los WARN
  `does not have a matching property` sin alterar el cristal.
- **Greeter sin `start-limit-hit`**: la unidad tiene `StartLimitIntervalSec=0` y el script
  aplica un debounce de 2 s por mtime; el path sigue activo y el service no queda failed.
- **Game Mode (Super+G) sin errores**: `~/.config/gamemode.ini` desactiva split-lock y el
  sondeo de iGPU; un LD_PRELOAD de usuario (`lib/gamemode-shell27.so`, cargado sólo por
  `gamemoded.service`) corrige el BE/0 vs BE/4 que causaba `Skipping ioprio`. La regla
  polkit `50-shell27-gamemode.rules` autoriza únicamente el helper del gobernador en la
  sesión activa; no se añadieron grupos ni se tocó el arranque. `gamemoded -t` pasa todas
  las pruebas. `Super+G` va por `shell27-gaming.sh` y registra/desregistra el juego en
  GameMode con `~/.local/bin/shell27-gamemode`; se quitó el `powerprofilesctl` inactivo
  porque TLP gestiona el perfil. Al salir se restauran blur, sombras y animaciones.
  El helper valida el registro en D-Bus (`ListGames`), así que sobrevive a un reinicio
  de `gamemoded` sin dejar un holder huérfano que diga `on` con 0 juegos registrados.
  La detección automática se dejó exactamente como venía (juego a pantalla
  completa, sin suspensión ni `resume`). La optimización del modo es propia:
  un solo `eval` desactiva blur, sombras, atenuación y animaciones, mpvpaper
  queda en SIGSTOP y un `flock` evita on/off concurrentes; MacShell usa la
  misma optimización.
  `restore.sh` es la fuente única de verdad: reinstala el helper, `shell27-gaming.sh`,
  la regla polkit si falta, fija `shell27_eq` como salida, verifica/reinstala los drivers
  Intel, conserva la documentación de atajos y aplica `VDPAU_DRIVER=va_gl` (la iGPU
  Intel no tiene backend NVIDIA: desaparece el WARN de Qt multimedia). El MacShell de
  respaldo queda alineado mediante `patch-macshell.py` y `macshell-gaming.sh`: detecta
  juegos en ventana, respeta el apagado manual y usa el mismo helper de GameMode.
  Todo cambio nuevo va aquí (o en `patch-qml.py` / `patch-macshell.py` /
  `patch-airdrop.py`) y se verifica en `shell27-install --doctor`.
  `shell27-perf baseline` / `shell27-perf now` / `shell27-perf clear` miden
  el coste real del modo gaming (CPU del compositor y del shell, efectos,
  gobernador y registro en GameMode) sin modificar nada.
  Helium decodifica vídeo por GPU con VA-API, sin cambiar su look.
  `shell27-hoy` da un resumen de un vistazo (shell, salud, audio, Bluetooth y
  modos) y `shell27-audio status|eq PRESET|output SINK|mute|unmute` manda el audio
  sin reiniciar PipeWire. El doctor avisa con el fallo concreto, no genérico.
  El listado completo de comandos (mantenimiento, GameMode, EQ, Bluetooth, IPC,
  drivers y MacShell) vive en `~/Escritorio/Atajos de teclado/Comandos - shell27.txt`
  y se reaplica desde `docs/` con `restore.sh`.
- **Fuentes**: los symlinks de `Nunito.ttf` y `NotoSerifDisplay.ttf` ya apuntan a archivos
  reales; el aviso de carga desapareció tras reiniciar el shell.
- **Sin cambios de estética**: se conservaron blur, fondos 6K, iconos `MacOS-Like-Dark`,
  GTK `MacTahoe-Dark`, animaciones, logo Mac mini del About y motion blur desactivado.

## Extras completos (26 nov 2026, segunda pasada)

- **Temas aplicados**: iconos `MacOS-Like-Dark` (el tema macOS oscuro original) y tema GTK
  `MacTahoe-Dark` en `~/.themes`. MacTahoe quedó instalado como respaldo, pero su variante
  `MacTahoe-dark` sólo cambiaba el nombre, no los iconos. `restore.sh` reaplica ambos en
  `gtk-3.0`, `gtk-4.0`, `gsettings` y `QS_ICON_THEME`.
- **Wallpaper macOS 26 Tahoe**: `26-Tahoe-Dark-4K.png` (copia optimizada del 6K
  original) fijado en `macbar.settings.json`
  (`wallpaperPath` y `wpRestorePath`) y aplicado con `awww`. Como `restore.sh` ya no
  sobrescribe los ajustes del usuario, este fondo se conserva tras reinicios y actualizaciones.
- **Login screen sincronizado**: el display manager es `greetd` y el greeter es
  **MacGreeter** (`/etc/greetd/config.toml`, backup en `.macshell-backup`). Como
  shell27 ya no llama a `macshell-start`, se instaló
  `~/.local/bin/shell27-greeter-sync` y una unidad `shell27-greeter-sync.path`
  que vigila `macbar/settings.json` y `macdock/settings.json`: al cambiar el
  fondo, el modo claro/oscuro, el reloj, el idioma o el teclado, se regenera
  `/var/lib/macshell-greeter/users/drew/` para que el login muestre lo mismo.
  No cambia el display manager ni escribe en `/etc`. `restore.sh` reinstala y
  activa la unidad tras cada actualización, y el doctor comprueba que greetd
  sigue usando MacGreeter y que `quickshell` sigue retenido en `0.3.2-1`.
- **Modo Goldberg (showcase privado)**: se activa y desactiva escribiendo
  `Goldberg` (también `goldberg`/`GOLDBERG`) en la terminal o con
  `Super+Alt+G`. Guarda los valores originales en
  `~/.local/state/shell27/goldberg/state.json` y, mientras está activo,
  oculta barra (incluidas sus capas), dock, widgets, notificaciones, Spotlight
  y Centro de control; pone el fondo negro y abre un Helium aislado en
  incógnito con una página local de showcase. Todo se aplica mediante el
  `IpcHandler` propio `goldberg` de `shell.qml`, sin escribir los JSON a mano:
  Quickshell persiste los valores y el comando `Goldberg status` / `Goldberg apps`
  permite consultar el estado, los lanzadores y el temporizador
  (`Goldberg timer 30` / `Goldberg timer off`). Incluye lanzadores seguros para
  Helium incógnito, Firefox privado, Finder, Thunar y Terminal. Es totalmente
  reversible: al repetir el comando (o al vencer el temporizador) se restauran
  los ajustes exactos y se cierra el grupo de procesos del perfil temporal. No
  vigila ni recoge datos de nadie: es sólo una capa de privacidad local para tu
  sesión. `restore.sh` reinstala el comando, el parche IPC, los lanzadores
  `Goldberg · ...` y el atajo tras cada actualización, y el doctor verifica que
  siguen disponibles.
- **Validación post-arranque**: `shell27-postboot-check` informa de kernel en
  vivo vs. instalado, greetd/MacGreeter, sincronización del greeter, quickshell,
  capas del shell, PipeWire, JBL, EQ, doctor, modo Goldberg y último snapshot.
  No reinicia nada: el asistente nunca ejecuta `reboot`. `restore.sh` lo
  reinstala y el doctor comprueba que esté disponible.
- **Bluetooth autoconnect genérico**: BlueZ 5.88 no expone `AutoConnect` en
  `Device1`, así que `shell27-bluetooth-autoconnect` espera a bluez, fuerza
  `pairable on` y conecta **cualquier dispositivo emparejado, de confianza, no
  bloqueado y no excluido** (auriculares, altavoz, TV, mouse, teclado, móvil).
  Un timer de usuario lo ejecuta 20 s después del arranque y cada 2 min; no
  toca PipeWire ni reinicia Bluetooth. Comandos: `status` para ver el estado,
  `skip MAC` / `unskip MAC` para excluir un dispositivo, y `off` / `on` para
  pausar o reactivar todo. `restore.sh` lo reinstala y el doctor verifica el timer.
- **Lanzadores shell27**: About, AirDrop, Clock, Reminders, Siri y **Finder** en
  `~/.local/share/applications` (Photos sigue siendo vista interna del shell).
  `shell27-finder.desktop` abre el clon de Finder que ya trae shell27 mediante
  `scripts/finder-launch`, reutilizando la ventana abierta si ya existe. Está fijado
  en `~/.config/macdock/pinned.json` justo después de Thunar. **`Super+E` sigue
  abriendo Thunar**; para Finder busca «Finder» en Spotlight/Aplicaciones o pulsa
  su icono en el dock. El icono usado es `system-file-manager` de
  `MacOS-Like-Dark` (carpeta azul con sonrisa, estilo macOS).
- **Gestores de archivos: sólo los dos que encajan con el tema** (se
  desinstalaron Pantheon Files, Nemo, Nautilus y Caja tras probarlos):
  - `thunar 4.20.10` — el de siempre: `Super+E` y abrir carpetas por defecto
    (`macshell-open-folder.desktop`), icono `org.xfce.thunar`.
  - Finder de shell27 — `shell27-finder.desktop`, icono `system-file-manager`
    de `MacOS-Like-Dark` (carpeta azul con sonrisa). Fijado en el dock junto a
    Thunar; abre la vista Finder integrada y reutiliza la ventana si ya existe.
  Ambos siguen el par claro/oscuro (`MacTahoe-Dark`/`MacTahoe-Light` y
  `MacOS-Like-Dark`). El lanzador del Finder vive en
  `~/.local/share/shell27-custom/applications/` y `restore.sh` lo reinstala.
- **Sonidos reales** en `~/.local/share/sounds/shell27` (shutter, trash, tink, timer,
  charge, alarm, pop).
- **Emoji de Apple** instalado en `~/.local/share/fonts/apple-emoji` con su regla
  `~/.config/fontconfig/conf.d/75-apple-emoji.conf`.
- **OpenRunde** registrada también como fuente del sistema en
  `~/.local/share/fonts/OpenRunde`; evita el WARN `Context2D: font families invalid`.
- **Crash de Wayland al descartar notificaciones**: el toast usaba una captura en vivo
  (`ui.glassSrc`) que se destruía con un frame en vuelo (`wl_display#1: invalid object`).
  `patch-qml.py` desactiva sólo la captura del toast (la barra y los menús mantienen su glass)
  y hace seguro el `dismiss()`.
- `Super+G` ya llama a `qs -c shell27 ipc call gaming toggle` (antes quedó MacShell).
- `restore.sh` reinicia shell27 automáticamente cuando cambian QML o el entorno.
- **No instalados a propósito**: SDDM (no está instalado y cambiaría el gestor de sesión) y
  Hyprglass (no hay binario compatible). Ninguno es necesario para el escritorio completo.
- Backup de esta pasada: `~/.local/share/rice-showcase/backups/pre-shell27-20261126-130903/gtk`.
- **Iconos oscuros**: se volvió a `MacOS-Like-Dark` en `gsettings`, `settings.ini` y
  `QS_ICON_THEME`; el tema GTK se mantiene en `MacTahoe-Dark`. `QT_LOGGING_RULES` incluye
  además `qt.qpa.services.warning=false` y `patch-qml.py` corrige `TypeToSiri.qml`
  (`parent.cascadeOffset` sin definir).
## Tus ajustes ya no se sobrescriben

- Antes `restore.sh` imponía los valores maestros de `settings/*.json`; por eso al reiniciar
  o actualizar se perdían cosas como la magnificación del dock. Ahora **sólo crea el archivo
  si no existe**; tus valores ganan siempre.
- `shell27-install.guard` hace una copia de `macbar`, `macdock`, `pinned` y `macwidgets`
  antes de actualizar y la vuelve a poner después de `restore.sh`.
- `--low-power` quedó bloqueado en el envoltorio (el instalador upstream desactiva la
  magnificación con esa opción).
- Copia de seguridad de tus ajustes actuales: `~/.local/share/shell27-custom/backups/user-settings-*`.

- **Si Qt se actualiza**: `shell27-rebuild-quickshell --check` avisa de la discrepancia y
  `shell27-rebuild-quickshell` recompila desde el PKGBUILD guardado en
  `~/.local/share/shell27-custom/quickshell/`. Mientras tanto `IgnorePkg = quickshell`
  impide que `pacman -Syu` instale el binario viejo que CachyOS distribuye.

## Mejoras de estabilidad del 26 nov 2026

- **Sonidos de Siri con carga diferida**: `patch-qml.py` deja los `MediaPlayer` de
  `SiriEdgeGlow.qml` sin `source` y asigna los archivos la primera vez que Siri se activa.
  Así desaparecen los dos avisos `Failed to open VDPAU backend libvdpau_nvidia.so` del
  arranque (esta máquina es Intel) y Qt Multimedia no decodifica dos archivos ociosos.
  El sonido sigue sonando igual cuando Siri se usa.
- **`MALLOC_ARENA_MAX=2`** en `~/.config/shell27/env` y en la copia maestra: menos
  fragmentación de memoria en el proceso que corre todo el día. No cambia render ni atajos.
- **Doctor reforzado**: `shell27-install --doctor` también verifica el guard, el env, la
  carga diferida de sonidos, los JSON de ajustes, `hyprctl configerrors` y que `qs` esté
  corriendo. Las opciones peligrosas (`--low-power`, etc.) siguen bloqueadas.
- **Rollback**: snapshots `#80 pre-shell27-mejoras-seguras-2026-11-26` y
  `#81 post-shell27-mejoras-seguras-2026-11-26`, además de la copia de los archivos
  tocados en `~/.local/share/shell27-custom/backups/mejoras-20261126-*`.

## Fondos claros / oscuros conectados

- `wpPairLight` / `wpPairDark` apuntan a las copias optimizadas
  `26-Tahoe-Light-4K.png` y `26-Tahoe-Dark-4K.png` (mismo fondo, 4x menos píxeles).
  Con `wallpaperAppearance: "auto"`, el modo oscuro mantiene el Tahoe oscuro y el
  modo claro cambia al Tahoe claro.
- `patch-qml.py` amplía `wpPairOf()` en `MacBar.qml`: ahora reconoce pares con sufijo
  (`-6K`) y también `Day` → claro / `Night` → oscuro, con la misma base y extensión.
  De 20 pares que detectaba el shell pasan a 28 sin renombrar ni copiar tus imágenes.
- `restore.sh` vuelve a aplicar el parche QML tras cada actualización; `guard` conserva
  tus JSON y el doctor comprueba que el par Light/Dark activo existe y es coherente,
  además de que las copias Tahoe 4K siguen presentes. Puedes elegir otro par desde la UI:
  `wallpaperPath`/`wpRestorePath` se conservan y se restauran tras reiniciar o actualizar.
- **Fondos «Color Palette» (r/wallpaper)**: cuatro JPG 3840x2160 en
  `~/Pictures/Wallpapers/Color Palette/`, con `FUENTES.txt`. `Color Palette-Dark.jpg`
  es el blanco y negro y `Color Palette-Light.jpg` el amarillo/rojo; comparten base
  para que el shell los reconozca como par modo oscuro/claro si los eliges. Los dos
  verdes quedan con nombres neutros y sin aplicar. `wallpaperPath`/`wpRestorePath`
  no se tocaron.
- **Logo del About This Linux**: `assets/linux-logo.png`, un Mac mini de Icons8
  (`https://img.icons8.com/fluent/1200/mac-mini.jpg`) con el fondo blanco vuelto
  transparente. Se instala en `~/.config/quickshell/shell27/assets/`; `restore.sh`
  borra cualquier `linux-logo.svg` anterior (el propio `about-info.sh` prefiere SVG)
  y reinicia el shell si el logo cambia, para que se vea al instante. El doctor
  comprueba que el About use el PNG y que no quede SVG viejo. Para volver al logo
  de CachyOS, borra ese PNG y ejecuta `shell27-restore`.
## Extras del 26 nov 2026 (continuación)

- **Fondos Tahoe optimizados**: `26-Tahoe-Dark-4K.png` y `26-Tahoe-Light-4K.png` a
  3008×3008 (4x menos píxeles; 50/51 MB → 8.8/8.9 MB). Los originales 6K siguen intactos
  y `restore.sh` regenera la copia si falta. Comparados a 1920×1080, el RMSE es 0,14%:
  visualmente idénticos.
- **Snapshot automático**: `shell27-install.guard` crea `pre-shell27-update-*` antes de
  instalar o actualizar. Se omite en `--doctor`. Se habilitó con
  `/etc/sudoers.d/shell27-snapper` (modo 440), que sólo permite
  `snapper -c root create ...` sin contraseña. El guard llama directamente a
  `sudo -n snapper -c root create`: comprobar `sudo -n true` siempre fallaba
  (no está permitido) y hacía saltar el snapshot. `snapper create` no imprime
  el número y el sudoers no permite `list`, así que se confirma por código de
  salida. Para desactivarlo: `sudo rm /etc/sudoers.d/shell27-snapper`.
- **Barra superior tras actualizar**: el guard devuelve los ajustes del usuario
  **antes** de que `restore.sh` reinicie el shell. Antes se hacía después: el
  shell arrancaba con el `barEnabled` que hubiera dejado el instalador y luego
  lo reescribía en memoria, así que la barra aparecía apagada y había que
  reactivarla en System Settings. El doctor comprueba que `barEnabled` sigue
  siendo un booleano válido; **no fuerza `true`**, respeta tu elección.
- Rollback de esta pasada: snapshot `#84 pre-extra-mejoras-2026-11-26` y copia en
  `~/.local/share/shell27-custom/backups/extras-20261126-*`.

## Latencia de red para juegos

- `Totalplay-CAB5-5G` tiene `802-11-wireless.powersave=disable` en NetworkManager,
  así que el ahorro de energía del Wi‑Fi no vuelve tras reiniciar. La subida pasó de
  ~29 Mbps a ~1.4 Gbps y el ping al router se estabilizó en ~3–6 ms.
- Antes de tocar nada se guardó el perfil en
  `~/.local/share/shell27-custom/backups/red-20261126-*` y el snapshot
  `pre-latencia-red-2026-11-26`. Para volver:
  `nmcli con mod "Totalplay-CAB5-5G" 802-11-wireless.powersave default`.
- `/etc/NetworkManager/dispatcher.d/99-no-wifi-powersave` (root, 755) reaplica
  `iw dev <iface> set power_save off` cada vez que sube el Wi‑Fi. Probado con una
  desconexión/reconexión real: `Power save: off` y ping al router 2.0 ms de media,
  mdev 0.57 ms. Para quitarlo: `sudo rm /etc/NetworkManager/dispatcher.d/99-no-wifi-powersave`.
- El doctor verifica el perfil persistente, el `power_save` en vivo y el dispatcher.
- No se activó `power-profiles-daemon` (TLP sigue al mando) ni se modificó el router.

## Sincronización GTK claro/oscuro (#5)

- `~/.local/bin/shell27-gtk-sync.sh` (copia maestra en `shell27-custom/`) aplica
  `MacTahoe-Dark`/`MacTahoe-Light`, `prefer-dark`/`prefer-light`, el flag de GTK3/4 y
  reposiciona los symlinks de `~/.config/gtk-4.0` al CSS del modo correspondiente.
- `patch-qml.py` añade la llamada justo después de escribir `color-scheme` en
  `MacBar.qml::setAppearance()`, respetando `commit` para no afectar al preview del
  asistente. Se reaplica tras actualizaciones.
- `restore.sh` ya no fuerza oscuro: lee `darkMode` de `macbar/settings.json` (dark por
  omisión) y usa el mismo script. Los iconos siguen fijos en `MacOS-Like-Dark`.
- Los cambios por voz de Siri que escriban `color-scheme` no pasan por este enganche;
  el shell los detecta en su sondeo de 3 s, pero el tema GTK puede quedar desfasado
  hasta el siguiente cambio desde la UI o un `restore`.

## Modo eco/foco (#3) y lazy-load (#4)

- `Super+Shift+E` o `qs -c shell27 ipc call eco toggle` activa el modo eco.
  `Super+E` se dejó para Thunar (ATAJOS.txt / hyprland.lua:285). Guarda sólo
  `animations:enabled` en `${XDG_RUNTIME_DIR}/shell27-eco.state`, lo pone en `false`
  y pausa las capturas live del glass y el vídeo de los widgets. No toca blur,
  sombras, perfil de energía, tema, iconos ni magnificación del Dock.
- Si Game Mode está activo (`shell27-gaming.state`), eco no escribe animaciones:
  Game Mode es el dueño de ese valor. `eco off` restaura exactamente lo guardado.
- `patch-qml.py` añade el flag `ecoMode`, el IPC y los `hold`s necesarios en
  `shell.qml`, y pausa `LiveWall` en `MacBar.qml`/`MacWidgets.qml`.
- Lazy-load: los backdrops de Spotlight, Switcher, Wallpapers y OSD ya no se
  mantienen calientes; se crean sólo cuando se abre su overlay. No se tocó el
  glass de la barra ni el Control Center para evitar parpadeos.
- Medición final (reposo, sin overlays): RSS ~608 MiB, PSS ~536 MiB, frente a
  RSS ~613 MiB / PSS ~545 MiB justo antes de estos cambios (y ~663/592 MiB al inicio
  de la sesión). Abrir Spotlight suma ~41 MiB y al cerrar se recupera casi todo;
  Control Center apenas varía. La ganancia es moderada porque jemalloc retiene
  páginas: se compara PSS, no RSS. No hubo errores QML ni cambios en temas,
  magnificación ni `reduceMotion` (sigue `false`).
- `patch-qml.py` distingue los parches que envuelven una línea (`old` dentro de
  `new`, comprobados por `new` completo) de los que la eliminan (comprobados por
  `old`). Simulación de actualización: los 9 QML reaplicados dos veces dan hashes
  idénticos.

## Siri sin control por voz (26 nov 2026, estado final)

- Decisión del usuario: **no quiere «Hey Siri» escuchando el micrófono**. Se
  deshicieron todos los cambios de voz (#6 y #7) y Siri quedó en su estado
  original: `siri_daemon.py` intacto, `siri_settings.json` con `en-US` y
  `en-US-GuyNeural`, `AppleIntelligenceSettings.qml` original y sin enlace
  `~/.config/quickshell/shell27/venv`.
- `wake_word_enabled` se fija en `false` desde `restore.sh`, así que
  `shell27-update` no vuelve a arrancar el daemon. Además `patch-qml.py` deja
  `wakeWordEnabled: false` como valor inicial en
  `AppleIntelligenceSettings.qml`: sin eso, el shell arrancaba el daemon durante
  el reload, antes de leer el JSON, y el doctor lo volvía a ver vivo. El doctor
  comprueba ambas cosas y que no haya PID de wake word. Siri sigue disponible
  por teclado (**Type-to-Siri**), que es el comportamiento base del shell.
- Se retiraron `patch-siri.py`, `shell27-siri-fix.sh`, `shell27-siri-fix`,
  el log `siri-daemon.log` y el backup temporal `siri-original/`. Los paquetes
  instalados en `~/.local/share/shell27/venv` se dejaron (no los usa nadie sin
  daemon y no afectan al escritorio).
- La carga diferida de sonidos de `SiriEdgeGlow.qml` se conserva: es una
  optimización de arranque, no control por voz.
- Rollback: snapshots **`#99 pre-rollback-siri-2026-11-26`** y
  **`#100 post-rollback-siri-sin-control-por-voz-2026-11-26`**. Para recuperar los
  parches de voz habría bastado `#99`; no se hizo porque no se desea.

## Bloqueo del escritorio del 26 nov 2026

- Causa: `widgets/StocksWidget.qml` tenía dos bloques de dibujo duplicados que usaban
  `W`/`H` sin definir. Lanzaban `ReferenceError` en cada repintado y mantenían `qs`
  consumiendo 70–100% de CPU. `drawSpark()` ya dibuja lo mismo, así que `patch-qml.py`
  elimina esos bloques y `restore.sh` lo reaplica tras actualizaciones.
- Reiniciar `qs` devolvió el escritorio; después del parche los avisos desaparecieron
  y el consumo bajó. El doctor comprueba que el parche siga aplicado.

## Presets de audio reales del panel de audífonos (26 nov 2026)

- Los seis presets del menú junto a la manzana (**Normal, Bass Boost, Soft,
  Dynamic, Clear, Treble Boost**) ya equalizan la salida real. Antes sólo
  guardaban el nombre y enviaban SPP a audífonos Samsung; sin Buds conectados
  no cambiaba el sonido.
- Se crea **un solo sink virtual** (`shell27_eq`) con seis filtros **biquad
  nativos** (`bq_lowshelf`/`bq_peaking`/`bq_highshelf`). Cambiar de preset
  reescribe las ganancias de ese mismo filtro, así que el menú de audio sólo
  muestra tu dispositivo real y `Shell27 EQ`, en vez de seis entradas: el
  mismo efecto práctico que Easy Effects sin instalar su app (arrastra
  dependencias KDE y no se integra con el panel de shell27). No se instalaron
  paquetes nuevos ni se tocó LADSPA. Configuración generada:
  `~/.config/pipewire/pipewire.conf.d/90-shell27-eq.conf`.
- Controlador: `~/.local/bin/shell27-eq-ctl` (copia maestra en
  `~/.local/share/shell27-custom/shell27-eq-ctl`). Comandos:
  `set "<Preset>"`, `off`, `status`, `regenerate`, `restart`, `boot`.
- `~/.config/quickshell/shell27/assets/mac-earbuds-ctl` llama al controlador
  desde `set-eq`, por lo que el panel y el audio siempre coinciden. Si hay
  Buds Samsung conectados se mantiene además el comando SPP `0x86` y
  `GalaxyBudsClient`; si no los hay, el EQ software funciona igual con
  altavoces o cualquier audífono Bluetooth.
- El volumen elegido se conserva en `eq-state.json`: el sink físico queda al
  100 % y `shell27_eq` hereda el volumen que muestra el deslizador, así que el
  recorrido es completo. Al cambiar de preset (Bass Boost → Dynamic, etc.) se
  relee **siempre el sink por defecto**, no un valor viejo del JSON: si tenías
  el slider al 100 % en la JBL, sigue al 100 % después del cambio.
  `shell27-eq-ctl off` traslada ese mismo volumen al hardware.
- El estado `spatial360` del JSON se sincroniza con el pipeline real, para que
  el interruptor del panel no muestre «On» cuando no hay proceso 360° activo.
- Al iniciar sesión, el servicio de usuario `shell27-eq.service` (instalado y
  habilitado por `restore.sh`) ejecuta `shell27-eq-ctl boot`: reaplica el preset
  guardado y su volumen, porque PipeWire puede reapuntar al sink físico al
  arrancar. El volumen se lee del propio `shell27_eq`, así que los cambios del
  deslizador de la UI no se pierden.
- Cambiar de preset mueve las 6 ganancias **en caliente** con `pw-cli set-param`
  (el mismo mecanismo que usa Easy Effects): **no se reinicia PipeWire**, así
  que pasar de Dynamic a Bass Boost (o a cualquier preset) con el JBL Go 3
  conectado ya no derriba el Bluetooth. El archivo de configuración se
  actualiza aparte para el próximo arranque.
- La configuración ya no fija `target.object`: WirePlumber enlaza la salida del
  filtro al dispositivo activo. Al conectar el JBL, el audio del EQ va al JBL
  sin recargar módulos, y el `node.link-group` del filtro evita el bucle cuando
  el sink por defecto es `shell27_eq`.
- `regenerate` sólo reescribe la configuración; el sink se crea al arrancar.
  El estado (`runtimeGains`) del comando `status` confirma que las ganancias
  aplicadas coinciden con el preset guardado.
- `patch-qml.py` reaplica los cambios en `mac-earbuds-ctl` tras actualizar,
  `restore.sh` reinstala el controlador, regenera la configuración y habilita
  el servicio. El guard incluye `eq-state.json` y `earbuds-state.json` entre
  los ajustes que conserva al actualizar, y el doctor comprueba el filtro
  único, las seis bandas, el controlador, que cambiar de preset no baje el
  volumen del slider, los enganches y el servicio de arranque.
- **Volumen por dispositivo**: `eq-state.json` guarda `deviceVolumes` con el
  volumen de cada sink real (JBL, altavoz interno, ...). El deslizador en vivo
  manda siempre en los presets y en `off`; el valor guardado se usa como
  referencia al arrancar o cuando no hay sink en vivo, nunca para bajar el
  volumen después de elegir otro preset. Cada cambio aprende el volumen real
  del momento, así que un valor antiguo no puede reaparecer.
- **Chequeo tras arrancar**: `shell27-eq-check.timer` espera 45 s
  (`Persistent=true`) y lanza `shell27-eq-check.service`, que ejecuta
  `shell27-eq-ctl check`. Verifica el sink, la configuración, el preset por
  defecto, las ganancias en vivo y que el EQ esté enlazado a un dispositivo
  real; avisa con `notify-send` **sólo si algo falla**. No tener el JBL
  conectado es informativo, no un error. `restore.sh` reinstala y habilita el
  servicio y el timer, y el doctor los comprueba.
- Rollback: snapshots **`#101 pre-arreglo-presets-audio-2026-11-26`**,
  **`#102 post-presets-audio-reales-2026-11-26`**,
  **`#103 post-eq-boot-y-actualizaciones-2026-11-26`** (seis sinks) y
  **`#104 post-eq-sink-unico-2026-11-26`** (un solo sink, estilo Easy Effects),
  **`#105 pre-fix-bluetooth-eq-2026-11-26`** y
  **`#106 post-eq-bluetooth-seguro-2026-11-26`** (ganancias en caliente, sin
  reinicio de PipeWire), **`#112 post-snapshot-automatico-2026-11-26`** y
  **`#116 post-actualizacion-pipewire-1.6.12-2026-11-26`**,
  **`#117 pre-mejoras-check-volumen-2026-11-26`** y
  **`#118 post-check-volumen-por-dispositivo-2026-11-26`**,
  **`#120 pre-fix-barra-tras-actualizacion-2026-11-26`** y
  **`#121 post-fix-barra-tras-actualizacion-2026-11-26`**.
  **Importante**: el config de Snapper `root` cubre `/` pero **no `/home`** (es
  otro subvolumen). Estos snapshots sirven para paquetes y `/etc`, **no para
  devolver la configuración del escritorio**. Para eso existe `shell27-reset`.
- Tras actualizar PipeWire `1.6.11 → 1.6.12` se probaron los seis presets con el
  JBL Go 3 conectado: cero reinicios de PipeWire, Bluetooth intacto, audio activo
  `paplay → shell27_eq → bluez_output`, `runtimeOk: true`. El controlador ahora
  detecta el dispositivo enlazado (`current_output_target()`), así que el volumen
  del hardware se lee del JBL y no del altavoz interno. `quickshell` sigue
  retenido en `0.3.2-1` (`IgnorePkg`). Los `.pacnew` de espejos/`pacman.conf`/
  `resolv.conf` **no se aplicaron** para no pisar `IgnorePkg` ni la red.
  Para volver al esquema de seis sinks:
  `sudo snapper -c root rollback 103`; al estado sin EQ real:
  `sudo snapper -c root rollback 101` (recuerda: eso no revierte `/home`).

## Rendimiento sin quitarle hermosura (28 nov 2026)

- Helium, Spotify y Vesktop usan los mismos flags GPU seguros: **VA-API** en
  Helium, más `enable-gpu-rasterization`, `enable-zero-copy` e
  `ignore-gpu-blocklist` en los tres. No cambian tema, fuentes, iconos ni
  animaciones; se aplican al abrir cada app de nuevo. Las copias maestras viven
  en `~/.local/share/shell27-custom/` y `restore.sh` las reinstala.
- El autostart de Plasma/KDE que no corre en Hyprland queda escondido con
  `Hidden=true` en `~/.config/autostart/` (`baloo_file`, `plasmashell`,
  `powerdevil`, `kaccess`, `gmenudbusmenuproxy`, `xembedsniproxy`,
  `polkit-kde-authentication-agent-1` y el fallback de sesión). **Vesktop y
  CachyOS Hello siguen arrancando** y no se toca nada de Limine.
- `/etc/tlp.d/99-shell27-perf.conf` pone `intel_pstate` en HWP equilibrado:
  gobernador `powersave` del driver P-state (no es el `powersave` clásico ni un
  modo lento), EPP `balance_performance`, `max_perf_pct=100` y `no_turbo=0`, así
  que el techo sigue siendo **4.8 GHz con turbo**. Con el gobernador
  `performance` el kernel bloqueaba el EPP en `performance` (EBUSY), que era lo
  que disparaba el throttling térmico previo. **No se activó `thermald` ni
  `power-profiles-daemon`.**
- El doctor comprueba los flags, los ocho `Hidden=true`, el drop-in de TLP, que
  el servicio esté habilitado y la configuración resuelta (para que aguante un
  reinicio), el EPP en caliente y que el turbo/techo sigan intactos.

## Si algo falla: plan en 4 pasos

1. `shell27-install --doctor` — dice exactamente qué comprobación falla.
2. `shell27-restore` — reaplica todos los parches, atajos, iconos, EQ y Siri.
3. `shell27-reset` — **botón de pánico**: devuelve la configuración estable del
   26-nov-2026 (barra, fondos, atajos, EQ, Siri), reaplica parches, **reinicia el
   shell** (para que la memoria coincida con el archivo) y pasa el doctor. Está
   probado. No toca discos, Limine ni CachyOS.
   - `Super+B` abre **Helium** (atajo del usuario). La barra se alterna con
     **`Super+Alt+B`**, para que el atajo del navegador nunca oculte la barra.
     Si ésta desaparece, usa `Super+Alt+B` o, si no vuelve, `shell27-reset`.
4. Si el shell no arranca en absoluto: `shell27-rebuild-quickshell`, y si aun así
   falla, cerrar sesión y entrar de nuevo. Los snapshots de Snapper son el último
   recurso para paquetes del sistema, no para tu configuración personal.

Nada de esto puede dejar el equipo sin arrancar: el kernel, Limine y CachyOS
quedan intactos; el peor caso es el escritorio, y se recupera con el paso 3.

