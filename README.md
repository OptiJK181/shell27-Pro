# shell27-Pro · rama `super-tahoe`

Mudanza funcional de nuestro perfil a la base **MacShell Tahoe** (`vsoultann/MacShell`,
rama `tahoe`, commit `dda7306`), hecha como una migración real tipo X11 → Wayland:
no es un bookmark ni un repo de adorno.

## Estado

- **Rama:** `super-tahoe` (experimental). `main` queda intacto.
- **Base importada:** `upstream-macshell/` (175 archivos, 59 QML).
- **Perfil a portar:** atajos, EQ real, Bluetooth, TLP, GPU iHD, AirDrop HTTPS,
  greeter MacGreeter, Plymouth original, Siri sin wake word, dock y docs.
- **Sesión del usuario:** NO se toca mientras se construye la rama.

## Principios de la mudanza

1. Mantener el escritorio funcional al final, con doctor/checks equivalentes.
2. No guardar `2313`, tokens ni secretos en ningún archivo.
3. No tocar discos, Limine, CachyOS, Plymouth original ni el display manager.
4. TLP sigue al mando; `power-profiles-daemon` queda enmascarado.
5. Quickshell permanece en `0.3.2-1`.
6. Todo cambio va en un script maestro y se verifica en el doctor de la rama.

## Estructura prevista

```text
upstream-macshell/   base Tahoe importada (sólo lectura)
custom/              parches y helpers de nuestro perfil, adaptados
scripts/             super-install, super-doctor, recuperación
docs/                documentación de la mudanza
```

La actualización se anunciará en el repo sólo cuando la rama pase sus checks.
