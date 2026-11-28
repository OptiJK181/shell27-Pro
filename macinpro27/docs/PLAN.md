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

## Fase 3 — saludo propio y Siri sin mic continuo

- Saludo “Hola, MacInPro27” al primer arranque: fondo SVG propio, apariencia y
  color de acento, sin descargas ni permisos, siguiendo la guía de onboarding
  de Apple (rápido, interactivo, opcional y con defaults listos). Hecho en
  Mexicali.
- Flag aislado en `~/.config/macinpro27` y marcador `.hello-seeded` para que
  reinstalar no vuelva a mostrarlo.
- Regla de ventana renombrada a `macinpro27-welcome-float`.
- `wpApplyAppearance()` quitado del saludo: el fondo elegido no se reaplica.
- `settings/siri_settings.json` y `AppleIntelligenceSettings.qml` dejan wake
  word, streaming continuo y palabras clave en falso/vacío de forma persistente.

## Fase 4 — asistente completo (no sólo claro/oscuro)

- `assets/SetupAssistant.qml` propio, copiado por `patch.py` de forma idempotente.
- Siete pasos: bienvenida, apariencia, barra, dock, sonido, atajos/Siri y resumen.
- Controles ya existentes (`GlassSwitch`, `GlassSlider`, `GlassSegmented`,
  `ThemePreview`) para no inventar widgets ni depender de QtQuick.Controls.
- Disparador de primer arranque vía `FileView` sobre el flag aislado, con el
  proceso legacy como respaldo; `macinpro27-ctl hello` lo reabre.
- Se pueden cambiar apariencia, acento, estilo/altura/blur de barra, iconos y
  magnificación del dock, reloj/fecha y sonidos de interfaz. No se exponen
  fondo, motion blur, EQ del sistema, micrófono, systemd, red ni hyprland.lua.

## Fase 5 — Hello de primer arranque

- Pantalla dedicada de bienvenida con estética de primer arranque de Mac:
  paleta Golden Gate (crema cálido, ámbar y azul grisáceo, vista en las
  referencias de macOS 27), logo Apple que ya trae la semilla, `Hello / hola /
  bonjour` en cursiva y animación escalonada de entrada.
- `Empezar` pasa al asistente completo; `Omitir configuración` cierra y marca el
  flag. Sin descargas: todo sale de los assets locales.
- La guía de onboarding de Apple se respeta: rápido, interactivo, opcional y
  después del arranque; sin permisos, descargas ni reinicio.

## Siguiente fase (alimentada por tu prueba)

- Panel propio de EQ reutilizando `shell27-eq-ctl`.
- Type-to-Siri con helper propio sin daemon.
- Ajustes finos de barra/dock y window switcher.
- Publicación de releases cortos y frecuentes, sin auto-update.
