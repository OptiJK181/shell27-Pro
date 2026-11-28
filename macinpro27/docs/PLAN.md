# Plan MacInPro27

## Fase 1 — núcleo aislado (esta entrega)

- Semilla: 77 QML del perfil protegido `shell27`, sin `wallpapers/` ni `.so`.
- Installer propio, sin sudo/systemd/red. Copia, parchea y crea ajustes separados.
- Control `macinpro27-ctl`: arranca `qs -c MacInPro27`, inyecta seis atajos y
  restaura los originales al apagar.
- Doctor de lectura: aislamiento, perfil, equipo protegido y sesión.

## Parches de la semilla

- `qs -c shell27` → `qs -c MacInPro27`.
- Rutas de configuración → `~/.config/macinpro27/...`.
- Datos → `~/.local/share/macinpro27/...`.
- Siri: `wake_words: []`, `live_voice_streaming: false`, sin clave guardada.
- Installer QML: `pkexec pacman` sustituido por un aviso.

## Reglas que no se mueven

- Quickshell `0.3.2-1`, Hyprland `0.57.2`.
- TLP activo; `power-profiles-daemon` enmascarado; `thermald` sin activar.
- EQ nativo de 6 biquads, único sink `shell27_eq`; sin EasyEffects.
- Iconos `MacOS-Like-Dark`, GTK `MacTahoe-Dark/Light`, fondo elegido y 6K intactos.
- Motion blur `enabled=false`, `samples=7`.
- greetd → MacGreeter; Plymouth `cachyos-bootanimation`.
- Bluetooth sin reintentos tras fallo; regla de no reintento intacta.
- Apple Music/Cider fuera; Siri sin wake word ni mic continuo.

## Fase 2 — modo diario (esta entrega)

- `macinpro27-daily on/off` cambia el módulo de Hyprland sin tocar `hyprland.lua`.
- Respaldo del `shell27-custom.lua` original y hash del `hyprland.lua` en el doctor.
- Reparación de enlaces externos que el renombrado global rompía:
  `hypr-shell27`, `shell27-lock`, `edge-tts`; botones de instalación desactivados.
- Sin `awww-daemon`: el fondo elegido no se mueve al entrar.

## Siguiente fase (alimentada por tu prueba)

- Panel propio de EQ reutilizando `shell27-eq-ctl`.
- Type-to-Siri con helper propio sin daemon.
- Ajustes finos de barra/dock y window switcher.
- Publicación de releases cortos y frecuentes, sin auto-update.
